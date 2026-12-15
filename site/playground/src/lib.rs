//! The Rivet compiler as WebAssembly, for the playground page: a game's
//! files in, as JSON, and its Luau or its errors out, as JSON. No
//! dependencies, so no generated glue: the page writes the input into memory
//! from `alloc`, calls `compile`, and reads `out_len` bytes from what it
//! gives back.
//!
//! In:  `{"level":"-O1","files":[["main.rivet","let x = 1\n..."], ...]}`
//! Out: `{"ok":true,"files":[["main.rivet",0]],"server":{"text":"...","lines":[0,1,...]},"client":null}`
//!  or  `{"ok":false,"errors":[{"file":"main.rivet","line":3,"col":7,"end_line":3,"end_col":11,"message":"...","help":null,"text":"..."}]}`
//!
//! `lines[i]` is the Rivet line of Luau line `i + 1` in the whole text, as
//! line maps count it; `files` names where each file starts.

use rivet::json::Json;
use rivet::optimize::Level;
use rivet::source::SourceFile;
use std::cell::RefCell;

thread_local! {
    static OUT: RefCell<Vec<u8>> = const { RefCell::new(Vec::new()) };
    static PANIC: RefCell<String> = const { RefCell::new(String::new()) };
}

/// Room for `len` bytes of input, which `compile` takes back.
#[unsafe(no_mangle)]
pub extern "C" fn alloc(len: usize) -> *mut u8 {
    let mut v = Vec::<u8>::with_capacity(len.max(1));
    let p = v.as_mut_ptr();
    std::mem::forget(v);
    p
}

/// Compiles the input at `ptr`, `len` bytes from `alloc`, and gives back
/// where the answer starts; `out_len` is its length.
///
/// # Safety
/// `ptr` and `len` come from one call of `alloc`, filled with UTF-8.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn compile(ptr: *mut u8, len: usize) -> *const u8 {
    std::panic::set_hook(Box::new(|info| {
        PANIC.with(|p| *p.borrow_mut() = info.to_string());
    }));
    let input = unsafe { Vec::from_raw_parts(ptr, len, len.max(1)) };
    let answer = match String::from_utf8(input) {
        Ok(text) => answer(&text),
        Err(_) => failed("the input is not UTF-8"),
    };
    OUT.with(|o| {
        let mut o = o.borrow_mut();
        *o = answer.write().into_bytes();
        o.as_ptr()
    })
}

/// The length of the last answer.
#[unsafe(no_mangle)]
pub extern "C" fn out_len() -> usize {
    OUT.with(|o| o.borrow().len())
}

/// Where the message of the last panic starts, when the compiler stopped on
/// a bug of its own; `out_len` is its length.
#[unsafe(no_mangle)]
pub extern "C" fn panic_message() -> *const u8 {
    let text = PANIC.with(|p| p.borrow().clone());
    OUT.with(|o| {
        let mut o = o.borrow_mut();
        *o = text.into_bytes();
        o.as_ptr()
    })
}

fn failed(message: &str) -> Json {
    Json::Obj(vec![
        ("ok".into(), Json::Bool(false)),
        (
            "errors".into(),
            Json::Arr(vec![Json::Obj(vec![
                ("message".into(), Json::Str(message.into())),
                ("text".into(), Json::Str(format!("error: {message}\n"))),
            ])]),
        ),
    ])
}

fn answer(input: &str) -> Json {
    let Ok(request) = Json::parse(input) else {
        return failed("the input is not JSON");
    };
    let level = request
        .get_str("level")
        .and_then(Level::parse)
        .unwrap_or(Level::O1);
    let mut files = Vec::new();
    if let Some(Json::Arr(given)) = request.get("files") {
        for f in given {
            if let Json::Arr(pair) = f
                && let [Json::Str(name), Json::Str(text)] = pair.as_slice()
            {
                files.push((name.clone(), text.clone()));
            }
        }
    }
    // A main.rivet is read as a game is, so `use rivet.round` finds the framework.
    let file = if files.len() == 1 && files[0].0 != "main.rivet" {
        let (name, text) = files.pop().unwrap();
        SourceFile::alone(name, text)
    } else {
        match rivet::project::load_files(files) {
            Ok(f) => f,
            Err(rivet::project::LoadError::At { file, text, diag }) => {
                let one = SourceFile::new(file, text);
                return errors(&[*diag], &one);
            }
            Err(rivet::project::LoadError::Io(e)) => return failed(&e),
        }
    };
    match rivet::compile_sides(&file, level) {
        Ok(sides) => Json::Obj(vec![
            ("ok".into(), Json::Bool(true)),
            (
                "files".into(),
                Json::Arr(
                    file.parts
                        .iter()
                        .map(|p| {
                            Json::Arr(vec![
                                Json::Str(p.name.clone()),
                                Json::Num(p.lines_before.to_string()),
                            ])
                        })
                        .collect(),
                ),
            ),
            ("server".into(), module(&sides.server)),
            (
                "client".into(),
                sides.client.as_ref().map_or(Json::Null, module),
            ),
            ("warnings".into(), listed(&sides.warnings, &file)),
        ]),
        Err(diags) => errors(&diags, &file),
    }
}

fn module(luau: &rivet::luau::Luau) -> Json {
    Json::Obj(vec![
        ("text".into(), Json::Str(luau.text.clone())),
        (
            "lines".into(),
            Json::Arr(
                luau.map
                    .lines
                    .iter()
                    .map(|l| Json::Num(l.to_string()))
                    .collect(),
            ),
        ),
    ])
}

fn errors(diags: &[rivet::diag::Diagnostic], file: &SourceFile) -> Json {
    Json::Obj(vec![
        ("ok".into(), Json::Bool(false)),
        ("errors".into(), listed(diags, file)),
    ])
}

/// Errors or warnings, each where it is and as the `rivet` command prints it.
fn listed(diags: &[rivet::diag::Diagnostic], file: &SourceFile) -> Json {
    let num = |n: u32| Json::Num(n.to_string());
    let list = diags
        .iter()
        .map(|d| {
            let (line, col) = file.line_col(d.span.start);
            let (end_line, end_col) = file.line_col(d.span.end.max(d.span.start));
            Json::Obj(vec![
                (
                    "file".into(),
                    Json::Str(file.parts[file.part_at(d.span.start)].name.clone()),
                ),
                ("line".into(), num(line)),
                ("col".into(), num(col)),
                ("end_line".into(), num(end_line)),
                ("end_col".into(), num(end_col)),
                ("message".into(), Json::Str(d.message.clone())),
                ("help".into(), d.help.clone().map_or(Json::Null, Json::Str)),
                ("text".into(), Json::Str(d.render(file))),
            ])
        })
        .collect();
    Json::Arr(list)
}
