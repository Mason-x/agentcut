// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Narration tokenisation and normalisation across Latin and CJK scripts.

/// True for CJK Unified Ideographs, Kana, and CJK Compatibility Ideographs.
pub fn is_han(c: char) -> bool {
    matches!(
        c as u32,
        0x3040..=0x30FF | 0x3400..=0x4DBF | 0x4E00..=0x9FFF | 0xF900..=0xFAFF
    )
}

fn is_cjk_wide(c: char) -> bool {
    matches!(
        c as u32,
        0x3000..=0x30FF
            | 0x3400..=0x4DBF
            | 0x4E00..=0x9FFF
            | 0xF900..=0xFAFF
            | 0xFF00..=0xFFEF
    ) || matches!(c, '“' | '”' | '‘' | '’' | '…' | '—')
}

fn is_open_mark(c: char) -> bool {
    matches!(c, '“' | '‘' | '（' | '《' | '「' | '『' | '(' | '[')
}

fn is_cjk_close(c: char) -> bool {
    matches!(
        c,
        '，' | '。'
            | '、'
            | '？'
            | '！'
            | '：'
            | '；'
            | '”'
            | '’'
            | '）'
            | '》'
            | '」'
            | '』'
            | '…'
            | '—'
    )
}

/// Normalises a token to lowercase ASCII alphanumeric + CJK characters for alignment.
pub fn norm(s: &str) -> String {
    s.chars()
        .filter_map(|c| {
            let lc = c.to_ascii_lowercase();
            if lc.is_ascii_alphanumeric() || is_han(lc) {
                Some(lc)
            } else {
                None
            }
        })
        .collect()
}

/// Splits text into alignment tokens.
///
/// Space-delimited Latin tokens stay intact (with attached punctuation); CJK runs
/// split into single characters, attaching trailing punctuation to the preceding
/// character and opening marks to the following character.
pub fn tokenize(text: &str) -> Vec<String> {
    #[derive(Clone, Copy, PartialEq, Eq)]
    enum Kind {
        None,
        Han,
        Alnum,
    }

    let mut out = Vec::new();
    for chunk in text.split_whitespace() {
        if !chunk.chars().any(is_han) {
            out.push(chunk.to_owned());
            continue;
        }
        let mut cur = String::new();
        let mut kind = Kind::None;
        let flush = |out: &mut Vec<String>, cur: &mut String, kind: &mut Kind| {
            if !cur.is_empty() {
                out.push(std::mem::take(cur));
                *kind = Kind::None;
            }
        };
        for c in chunk.chars() {
            if is_han(c) {
                if kind != Kind::None {
                    flush(&mut out, &mut cur, &mut kind);
                }
                cur.push(c);
                kind = Kind::Han;
            } else if c.is_alphanumeric() {
                let ends_cjk_close = cur.chars().last().is_some_and(is_cjk_close);
                if kind == Kind::Han || ends_cjk_close {
                    flush(&mut out, &mut cur, &mut kind);
                }
                cur.push(c);
                kind = Kind::Alnum;
            } else if is_open_mark(c) {
                if kind != Kind::None {
                    flush(&mut out, &mut cur, &mut kind);
                }
                cur.push(c);
            } else if cur.is_empty() && !out.is_empty() {
                if let Some(last) = out.last_mut() {
                    last.push(c);
                }
            } else {
                cur.push(c);
            }
        }
        flush(&mut out, &mut cur, &mut kind);
    }
    out
}

/// Rejoins tokens with spaces between Latin words and none adjacent to CJK marks.
pub fn join_tokens(tokens: &[String]) -> String {
    let mut s = String::new();
    for tok in tokens {
        if !s.is_empty() {
            let prev_cjk = s.chars().last().is_some_and(is_cjk_wide);
            let next_cjk = tok.chars().next().is_some_and(is_cjk_wide);
            if !prev_cjk && !next_cjk {
                s.push(' ');
            }
        }
        s.push_str(tok);
    }
    s
}

/// True when `token` terminates a sentence (`.`, `!`, `?`, `…`, `。`, `！`, `？`,
/// optionally followed by closing quotes or brackets).
pub fn is_sentence_end(token: &str) -> bool {
    let trimmed = token.trim_end_matches(|c: char| {
        matches!(c, '"' | '\'' | '’' | '”' | ')' | ']' | '）' | '」' | '』')
    });
    trimmed
        .chars()
        .last()
        .is_some_and(|c| matches!(c, '.' | '!' | '?' | '…' | '。' | '！' | '？'))
}
