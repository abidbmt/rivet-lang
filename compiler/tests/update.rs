//! `rivet update` against a stand-in for GitHub on this machine: the release
//! it reads, the file it downloads through a redirect, and the new rivet's
//! `setup`, which it runs.
#![cfg(unix)]

use std::io::{BufRead, BufReader, Write};
use std::net::TcpListener;
use std::process::Command;
use std::sync::{Arc, Mutex};

/// A ZIP file of stored entries, as `rivet::archive::zip_entries` reads.
fn zip(files: &[(&str, &[u8])]) -> Vec<u8> {
    let mut out = Vec::new();
    let mut central = Vec::new();
    for (name, data) in files {
        let crc = rivet::archive::crc32(data);
        let offset = out.len() as u32;
        let head = |sig: u32, central: bool| {
            let mut h = sig.to_le_bytes().to_vec();
            if central {
                h.extend(20u16.to_le_bytes());
            }
            h.extend(20u16.to_le_bytes()); // version needed
            h.extend(0u16.to_le_bytes()); // flags
            h.extend(0u16.to_le_bytes()); // stored
            h.extend(0u32.to_le_bytes()); // time and date
            h.extend(crc.to_le_bytes());
            h.extend((data.len() as u32).to_le_bytes());
            h.extend((data.len() as u32).to_le_bytes());
            h.extend((name.len() as u16).to_le_bytes());
            h.extend(0u16.to_le_bytes()); // extra
            if central {
                h.extend([0u8; 6]); // comment, disk, internal attributes
                h.extend(0u32.to_le_bytes()); // external attributes
                h.extend(offset.to_le_bytes());
            }
            h.extend(name.as_bytes());
            h
        };
        out.extend(head(0x0403_4b50, false));
        out.extend(*data);
        central.extend(head(0x0201_4b50, true));
    }
    let at = out.len() as u32;
    let n = files.len() as u16;
    out.extend(&central);
    out.extend(0x0605_4b50u32.to_le_bytes());
    out.extend([0u8; 4]);
    out.extend(n.to_le_bytes());
    out.extend(n.to_le_bytes());
    out.extend((central.len() as u32).to_le_bytes());
    out.extend(at.to_le_bytes());
    out.extend(0u16.to_le_bytes());
    out
}

/// Serves GitHub's answers until the test ends; returns its address and the
/// requests it heard, each as its line and its Authorization header.
fn stand_in(tag: &'static str) -> (String, Arc<Mutex<Vec<String>>>) {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let base = format!("http://{}", listener.local_addr().unwrap());
    let heard = Arc::new(Mutex::new(Vec::new()));
    let log = heard.clone();
    let asset = format!("rivet-{}.zip", std::env::consts::OS);
    let file = zip(&[
        ("rivet", b"#!/bin/sh\necho \"new rivet ran: $1\"\n"),
        ("luau", b"#!/bin/sh\n"),
    ]);
    std::thread::spawn(move || {
        for stream in listener.incoming() {
            let mut stream = stream.unwrap();
            let mut reader = BufReader::new(stream.try_clone().unwrap());
            let mut line = String::new();
            reader.read_line(&mut line).unwrap();
            let mut auth = String::new();
            loop {
                let mut h = String::new();
                reader.read_line(&mut h).unwrap();
                if h == "\r\n" || h.is_empty() {
                    break;
                }
                if let Some(v) = h.strip_prefix("Authorization: ") {
                    auth = v.trim().to_string();
                }
            }
            let path = line.split(' ').nth(1).unwrap_or("").to_string();
            log.lock().unwrap().push(format!("{path} {auth}"));
            let (status, extra, body): (&str, String, Vec<u8>) = match path.as_str() {
                _ if auth == "Bearer blind" => ("404 Not Found", String::new(), Vec::new()),
                "/repos/abidbmt/rivet-lang/releases/latest" => (
                    "200 OK",
                    String::new(),
                    format!(
                        "{{\"tag_name\":\"{tag}\",\"assets\":[{{\"id\":9,\"name\":\"{asset}\"}}]}}"
                    )
                    .into_bytes(),
                ),
                "/repos/abidbmt/rivet-lang/releases/assets/9" => (
                    "302 Found",
                    "Location: /stored/9\r\n".to_string(),
                    Vec::new(),
                ),
                "/stored/9" => ("200 OK", String::new(), file.clone()),
                _ => ("404 Not Found", String::new(), Vec::new()),
            };
            let _ = write!(
                stream,
                "HTTP/1.1 {status}\r\n{extra}Content-Length: {}\r\nConnection: close\r\n\r\n",
                body.len()
            );
            let _ = stream.write_all(&body);
        }
    });
    (base, heard)
}

#[test]
fn update_downloads_the_release_and_runs_its_setup() {
    let (base, heard) = stand_in("v999.0.7");
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("update")
        .env("RIVET_GITHUB", &base)
        .env("GITHUB_TOKEN", "t0ken")
        .output()
        .unwrap();
    let said =
        String::from_utf8_lossy(&out.stdout).to_string() + &String::from_utf8_lossy(&out.stderr);
    assert!(out.status.success(), "{said}");
    assert!(said.contains("downloaded rivet 999.0.7"), "{said}");
    assert!(said.contains("new rivet ran: setup"), "{said}");
    let heard = heard.lock().unwrap();
    assert_eq!(
        heard[..2],
        [
            "/repos/abidbmt/rivet-lang/releases/latest Bearer t0ken".to_string(),
            "/repos/abidbmt/rivet-lang/releases/assets/9 Bearer t0ken".to_string(),
        ],
        "{heard:?}"
    );
}

#[test]
fn update_without_a_login_downloads_with_none() {
    let (base, heard) = stand_in("v999.0.8");
    let home = std::env::temp_dir().join(format!("rivet-update-home-{}", std::process::id()));
    std::fs::create_dir_all(&home).unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("update")
        .env_remove("GITHUB_TOKEN")
        .env_remove("GH_TOKEN")
        .env("HOME", &home)
        .env("XDG_CONFIG_HOME", &home)
        .env("RIVET_GITHUB", &base)
        .output()
        .unwrap();
    let said =
        String::from_utf8_lossy(&out.stdout).to_string() + &String::from_utf8_lossy(&out.stderr);
    assert!(out.status.success(), "{said}");
    assert!(said.contains("new rivet ran: setup"), "{said}");
    let heard = heard.lock().unwrap();
    assert_eq!(
        heard[..2],
        [
            "/repos/abidbmt/rivet-lang/releases/latest ".to_string(),
            "/repos/abidbmt/rivet-lang/releases/assets/9 ".to_string(),
        ],
        "{heard:?}"
    );
}

#[test]
fn a_login_that_cannot_see_rivet_is_left_out() {
    let (base, heard) = stand_in("v999.0.9");
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("update")
        .env("RIVET_GITHUB", &base)
        .env("GITHUB_TOKEN", "blind")
        .output()
        .unwrap();
    let said =
        String::from_utf8_lossy(&out.stdout).to_string() + &String::from_utf8_lossy(&out.stderr);
    assert!(out.status.success(), "{said}");
    assert!(said.contains("new rivet ran: setup"), "{said}");
    let heard = heard.lock().unwrap();
    assert_eq!(
        heard[..3],
        [
            "/repos/abidbmt/rivet-lang/releases/latest Bearer blind".to_string(),
            "/repos/abidbmt/rivet-lang/releases/latest ".to_string(),
            "/repos/abidbmt/rivet-lang/releases/assets/9 ".to_string(),
        ],
        "{heard:?}"
    );
}

#[test]
fn an_update_that_fails_says_the_line_that_installs() {
    let (base, _) = stand_in("v999.0.10");
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("update")
        .env("RIVET_GITHUB", format!("{base}/nowhere"))
        .env("GITHUB_TOKEN", "t0ken")
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success(), "{said}");
    assert!(said.contains("GitHub gave 404"), "{said}");
    assert!(said.contains("main/install.sh | sh"), "{said}");
}
