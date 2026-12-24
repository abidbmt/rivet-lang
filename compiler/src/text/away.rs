//! What a player reads when this server can't keep their save and lets them
//! go: Rivet's words, in the languages here, or the game's own, a `text`
//! block of the lines Rivet declares, `SentAway`:
//!
//! ```text
//! text SentAway in English {
//!     Elsewhere => "Your garden is still open on another server. Come back in a few minutes!"
//!     OldServer => "We've just updated, and this server hasn't. Join again!"
//!     Unreachable => "Your garden is safe, but Roblox can't open it now. Come back in a few minutes!"
//! }
//! ```
//!
//! A game's block takes the place of Rivet's words in its language; the other
//! languages keep Rivet's. The lines are text alone, so they are in the
//! server's Luau as they are (`runtime.rs`, `let_go`), and a game that writes
//! none of them has no more of `rivet.text` for it.

use super::{Found, and_list, unknown_language};
use crate::diag::Diagnostic;
use crate::syntax::tree::{DeclKind, ExprKind, Piece, StmtId, StmtKind, Tree};

/// The name of the lines a player reads when they are sent away over a save.
pub const NAME: &str = "SentAway";

/// The lines, in the order `OURS` writes them, and when each is read.
const LINES: [(&str, &str); 3] = [
    ("Elsewhere", "another server has their save"),
    (
        "OldServer",
        "this server runs an older version of the game than their save",
    ),
    ("Unreachable", "Roblox can't load their save"),
];

/// Roblox shows its own message for one that is longer (creator-docs,
/// `Player:Kick`, 2026-12-24).
const MOST_BYTES: usize = 500;

/// A game's own words in one language: a line each, in `LINES`' order.
#[derive(Clone, Debug)]
pub struct Said {
    pub code: &'static str,
    pub lines: [String; 3],
}

/// Rivet's words, by CLDR's code of their language. English is read by who
/// reads none of them.
const OURS: &[(&str, [&str; 3])] = &[
    (
        "ar",
        [
            "تقدمك محفوظ، لكنه مستخدم الآن على خادم آخر. انضم مجددًا بعد بضع دقائق.",
            "تقدمك محفوظ، لكن هذا الخادم يشغّل إصدارًا أقدم من اللعبة. انضم مجددًا.",
            "تقدمك محفوظ، لكن لا يمكن تحميله الآن. انضم مجددًا بعد بضع دقائق.",
        ],
    ),
    (
        "de",
        [
            "Dein Spielstand ist sicher, wird aber gerade auf einem anderen Server verwendet. Bitte tritt in ein paar Minuten wieder bei.",
            "Dein Spielstand ist sicher, aber dieser Server läuft mit einer älteren Version des Spiels. Bitte tritt noch einmal bei.",
            "Dein Spielstand ist sicher, kann aber gerade nicht geladen werden. Bitte tritt in ein paar Minuten wieder bei.",
        ],
    ),
    (
        "en",
        [
            "Your progress is safe, but it is in use on another server. Please join again in a few minutes.",
            "Your progress is safe, but this server runs an older version of the game. Please join again.",
            "Your progress is safe, but it can't be loaded right now. Please join again in a few minutes.",
        ],
    ),
    (
        "es",
        [
            "Tu progreso está a salvo, pero se está usando en otro servidor. Vuelve a entrar en unos minutos.",
            "Tu progreso está a salvo, pero este servidor usa una versión anterior del juego. Vuelve a entrar.",
            "Tu progreso está a salvo, pero ahora mismo no se puede cargar. Vuelve a entrar en unos minutos.",
        ],
    ),
    (
        "fil",
        [
            "Ligtas ang progress mo, pero ginagamit pa ito sa ibang server. Sumali ulit pagkalipas ng ilang minuto.",
            "Ligtas ang progress mo, pero mas lumang bersyon ng laro ang nasa server na ito. Sumali ulit.",
            "Ligtas ang progress mo, pero hindi ito ma-load ngayon. Sumali ulit pagkalipas ng ilang minuto.",
        ],
    ),
    (
        "fr",
        [
            "Votre progression est en sécurité, mais elle est utilisée sur un autre serveur. Revenez dans quelques minutes.",
            "Votre progression est en sécurité, mais ce serveur utilise une version plus ancienne du jeu. Rejoignez-le à nouveau.",
            "Votre progression est en sécurité, mais elle ne peut pas être chargée pour le moment. Revenez dans quelques minutes.",
        ],
    ),
    (
        "id",
        [
            "Progresmu aman, tetapi sedang dipakai di server lain. Silakan masuk lagi dalam beberapa menit.",
            "Progresmu aman, tetapi server ini menjalankan versi game yang lebih lama. Silakan masuk lagi.",
            "Progresmu aman, tetapi belum bisa dimuat saat ini. Silakan masuk lagi dalam beberapa menit.",
        ],
    ),
    (
        "it",
        [
            "I tuoi progressi sono al sicuro, ma sono in uso su un altro server. Rientra tra qualche minuto.",
            "I tuoi progressi sono al sicuro, ma questo server usa una versione precedente del gioco. Prova a rientrare.",
            "I tuoi progressi sono al sicuro, ma ora non è possibile caricarli. Rientra tra qualche minuto.",
        ],
    ),
    (
        "ja",
        [
            "進行状況は無事ですが、別のサーバーで使用中です。数分後にもう一度参加してください。",
            "進行状況は無事ですが、このサーバーのゲームは古いバージョンです。もう一度参加してください。",
            "進行状況は無事ですが、今は読み込めません。数分後にもう一度参加してください。",
        ],
    ),
    (
        "ko",
        [
            "진행 상황은 안전하지만 다른 서버에서 사용 중입니다. 몇 분 후에 다시 참가해 주세요.",
            "진행 상황은 안전하지만 이 서버는 게임의 이전 버전을 실행 중입니다. 다시 참가해 주세요.",
            "진행 상황은 안전하지만 지금은 불러올 수 없습니다. 몇 분 후에 다시 참가해 주세요.",
        ],
    ),
    (
        "pl",
        [
            "Twoje postępy są bezpieczne, ale są teraz używane na innym serwerze. Dołącz ponownie za kilka minut.",
            "Twoje postępy są bezpieczne, ale ten serwer działa na starszej wersji gry. Dołącz ponownie.",
            "Twoje postępy są bezpieczne, ale nie można ich teraz wczytać. Dołącz ponownie za kilka minut.",
        ],
    ),
    (
        "pt",
        [
            "Seu progresso está seguro, mas está em uso em outro servidor. Entre de novo em alguns minutos.",
            "Seu progresso está seguro, mas este servidor usa uma versão mais antiga do jogo. Entre de novo.",
            "Seu progresso está seguro, mas não pode ser carregado agora. Entre de novo em alguns minutos.",
        ],
    ),
    (
        "ru",
        [
            "Ваш прогресс в безопасности, но сейчас он используется на другом сервере. Зайдите снова через несколько минут.",
            "Ваш прогресс в безопасности, но на этом сервере более старая версия игры. Зайдите снова.",
            "Ваш прогресс в безопасности, но сейчас его не удаётся загрузить. Зайдите снова через несколько минут.",
        ],
    ),
    (
        "th",
        [
            "ความคืบหน้าของคุณปลอดภัย แต่กำลังถูกใช้งานอยู่ในเซิร์ฟเวอร์อื่น โปรดเข้าร่วมใหม่ในอีกไม่กี่นาที",
            "ความคืบหน้าของคุณปลอดภัย แต่เซิร์ฟเวอร์นี้ใช้เกมเวอร์ชันเก่ากว่า โปรดเข้าร่วมใหม่อีกครั้ง",
            "ความคืบหน้าของคุณปลอดภัย แต่ยังโหลดไม่ได้ในขณะนี้ โปรดเข้าร่วมใหม่ในอีกไม่กี่นาที",
        ],
    ),
    (
        "tr",
        [
            "İlerlemen güvende, ama şu anda başka bir sunucuda kullanılıyor. Lütfen birkaç dakika sonra tekrar katıl.",
            "İlerlemen güvende, ama bu sunucu oyunun daha eski bir sürümünü çalıştırıyor. Lütfen tekrar katıl.",
            "İlerlemen güvende, ama şu anda yüklenemiyor. Lütfen birkaç dakika sonra tekrar katıl.",
        ],
    ),
    (
        "vi",
        [
            "Tiến trình của bạn vẫn an toàn, nhưng đang được dùng trên một máy chủ khác. Hãy vào lại sau vài phút.",
            "Tiến trình của bạn vẫn an toàn, nhưng máy chủ này đang chạy phiên bản cũ hơn của trò chơi. Hãy vào lại.",
            "Tiến trình của bạn vẫn an toàn, nhưng hiện chưa thể tải được. Hãy vào lại sau vài phút.",
        ],
    ),
    (
        "zh",
        [
            "你的进度很安全，但正在另一个服务器上使用。请过几分钟再加入。",
            "你的进度很安全，但这个服务器运行的是旧版本的游戏。请重新加入。",
            "你的进度很安全，但现在无法加载。请过几分钟再加入。",
        ],
    ),
    (
        "zh-Hant",
        [
            "你的進度很安全，但正在另一個伺服器上使用。請過幾分鐘再加入。",
            "你的進度很安全，但這個伺服器執行的是舊版本的遊戲。請重新加入。",
            "你的進度很安全，但現在無法載入。請過幾分鐘再加入。",
        ],
    ),
];

/// Whether the game keeps anything for its players.
fn saves(tree: &Tree) -> bool {
    tree.top.iter().any(|&id| {
        matches!(&tree.stmt(id).kind, StmtKind::Decl { mods, decl: DeclKind::Struct { .. }, .. }
            if mods.iter().any(|m| m.text == "saved"))
    })
}

/// A line's text, when it is text alone.
fn text_alone(tree: &Tree, body: StmtId) -> Option<String> {
    let StmtKind::Expr(e) = tree.stmt(body).kind else {
        return None;
    };
    match &tree.expr(e).kind {
        ExprKind::String(s) => Some(s.clone()),
        ExprKind::Interp(pieces) => pieces
            .iter()
            .map(|p| match p {
                Piece::Text(s) => Some(s.as_str()),
                Piece::Expr(_) => None,
            })
            .collect(),
        _ => None,
    }
}

/// The game's own words, from its blocks of `SentAway`.
pub(super) fn read(tree: &Tree, blocks: &[Found], diags: &mut Vec<Diagnostic>) -> Vec<Said> {
    let all = || and_list(LINES.iter().map(|(n, _)| format!("`{n}`")));
    let mut out: Vec<Said> = Vec::new();
    for block in blocks {
        if !saves(tree) {
            diags.push(
                Diagnostic::new(
                    block.name.span,
                    "`SentAway` is what a player reads when their save can't be kept here, and this game saves nothing",
                )
                .help("it needs a `saved struct`, whose players it is for"),
            );
        }
        if let Some(p) = block.public {
            diags.push(
                Diagnostic::new(
                    p,
                    "`pub` goes where lines are declared, and Rivet declares `SentAway`'s",
                )
                .help(format!(
                    "write `text {NAME} in {} {{ ... }}`",
                    block.language.text
                )),
            );
        }
        let Some(lang) = super::language(&block.language.text) else {
            diags.push(unknown_language(&block.language));
            continue;
        };
        if out.iter().any(|s| s.code == lang.code) {
            diags.push(
                Diagnostic::new(
                    block.language.span,
                    format!("the lines `{NAME}` are in {} twice", lang.name),
                )
                .help("write each language's lines in one block"),
            );
            continue;
        }
        let mut lines: [Option<String>; 3] = [None, None, None];
        for line in &block.lines {
            let name = &line.name;
            let Some(at) = LINES.iter().position(|(n, _)| *n == name.text) else {
                let close = crate::check::nearest_name(&name.text, LINES.iter().map(|(n, _)| *n));
                let d = Diagnostic::new(
                    name.span,
                    format!(
                        "the lines `{NAME}` have no line `{}`: Rivet declares them",
                        name.text
                    ),
                );
                diags.push(match close {
                    Some(c) => d.help(format!("did you mean `{c}`?")),
                    None => d.help(format!("they are {}", all())),
                });
                continue;
            };
            if lines[at].is_some() {
                diags.push(
                    Diagnostic::new(
                        name.span,
                        format!("the line `{}` is written twice in {}", name.text, lang.name),
                    )
                    .help("name each line once"),
                );
                continue;
            }
            if let Some((v, _)) = line.values.iter().flatten().next() {
                diags.push(
                    Diagnostic::new(
                        v.span,
                        format!("the line `{}` has no value `{}`", name.text, v.text),
                    )
                    .help(format!("write `{} => \"...\"`", name.text)),
                );
            }
            let span = tree.stmt(line.body).span;
            let said = text_alone(tree, line.body);
            match &said {
                None => diags.push(
                    Diagnostic::new(
                        span,
                        format!("a line of `{NAME}` is text alone, with nothing worked out in it"),
                    )
                    .help("Roblox shows it in its own window once the player is out of the game"),
                ),
                Some(s) if s.len() > MOST_BYTES => diags.push(
                    Diagnostic::new(
                        span,
                        format!(
                            "a line of `{NAME}` is at most {MOST_BYTES} bytes, and this one is {}",
                            s.len()
                        ),
                    )
                    .help("Roblox shows its own message in place of a longer one"),
                ),
                _ => {}
            }
            lines[at] = Some(said.unwrap_or_default());
        }
        let missing: Vec<&(&str, &str)> = LINES
            .iter()
            .zip(&lines)
            .filter(|(_, l)| l.is_none())
            .map(|(l, _)| l)
            .collect();
        if !missing.is_empty() {
            diags.push(
                Diagnostic::new(
                    block.language.span,
                    format!(
                        "the {} lines `{NAME}` have no {} for {}",
                        lang.name,
                        if missing.len() == 1 { "line" } else { "lines" },
                        and_list(missing.iter().map(|(n, _)| format!("`{n}`")))
                    ),
                )
                .help(
                    missing
                        .iter()
                        .map(|(n, when)| format!("`{n}` is for when {when}"))
                        .collect::<Vec<_>>()
                        .join("; "),
                ),
            );
        }
        out.push(Said {
            code: lang.code,
            lines: lines.map(Option::unwrap_or_default),
        });
    }
    out
}

/// The table `let_go` reads: each line in each language, the game's words
/// over Rivet's.
pub fn luau(said: &[Said]) -> String {
    let mut codes: Vec<&'static str> = OURS.iter().map(|(c, _)| *c).collect();
    codes.extend(said.iter().map(|s| s.code));
    codes.sort_by_key(|c| c.to_lowercase());
    codes.dedup();
    let mut out = String::from("\tlocal AWAY = {\n");
    for (i, (name, _)) in LINES.iter().enumerate() {
        out.push_str(&format!("\t\t{name} = {{\n"));
        for &code in &codes {
            let own = said.iter().find(|s| s.code == code);
            let words = match own {
                Some(s) => s.lines[i].as_str(),
                None => OURS.iter().find(|(c, _)| *c == code).map_or("", |w| w.1[i]),
            };
            let key = if code.contains('-') {
                format!("[\"{code}\"]")
            } else {
                code.to_string()
            };
            out.push_str(&format!("\t\t\t{key} = {},\n", crate::luau::quoted(words)));
        }
        out.push_str("\t\t},\n");
    }
    out.push_str("\t}\n");
    out
}

#[cfg(test)]
mod tests {
    use super::super::cldr;
    use super::*;

    /// Each language is one of Roblox's, written once, and no line is longer
    /// than Roblox shows.
    #[test]
    fn rivets_words_are_in_languages_roblox_has() {
        for (i, (code, lines)) in OURS.iter().enumerate() {
            assert!(
                cldr::LANGUAGES.iter().any(|l| l.code == *code),
                "no language {code}"
            );
            assert!(!OURS[..i].iter().any(|(c, _)| c == code), "{code} twice");
            for line in lines {
                assert!(!line.is_empty() && line.len() <= MOST_BYTES, "{line}");
            }
        }
    }
}
