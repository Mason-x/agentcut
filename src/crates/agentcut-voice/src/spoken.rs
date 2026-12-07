// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Spoken-form expansions for numbers, years, currencies, percentages,
//! ordinals, fractions, decimals, powers, and mathematical symbols in English
//! and Chinese so Whisper transcriptions align reliably with written scripts.

use crate::tokens::norm;

const ONES: &[&str] = &[
    "zero",
    "one",
    "two",
    "three",
    "four",
    "five",
    "six",
    "seven",
    "eight",
    "nine",
    "ten",
    "eleven",
    "twelve",
    "thirteen",
    "fourteen",
    "fifteen",
    "sixteen",
    "seventeen",
    "eighteen",
    "nineteen",
];
const TENS: &[&str] = &[
    "", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety",
];
const SCALES: &[(u64, &str)] = &[
    (1_000_000_000, "billion"),
    (1_000_000, "million"),
    (1_000, "thousand"),
];
const CN_DIGITS: [char; 10] = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];

fn under_100(n: u64) -> Vec<String> {
    let n = n as usize;
    if n < 20 {
        vec![ONES[n].to_owned()]
    } else if !n.is_multiple_of(10) {
        vec![TENS[n / 10].to_owned(), ONES[n % 10].to_owned()]
    } else {
        vec![TENS[n / 10].to_owned()]
    }
}

fn under_1000(n: u64) -> Vec<Vec<String>> {
    if n < 100 {
        return vec![under_100(n)];
    }
    let h = vec![ONES[(n / 100) as usize].to_owned(), "hundred".to_owned()];
    let r = n % 100;
    if r == 0 {
        vec![h]
    } else {
        let mut a = h.clone();
        a.extend(under_100(r));
        let mut b = h;
        b.push("and".to_owned());
        b.extend(under_100(r));
        vec![a, b]
    }
}

/// Common English cardinal word expansions of `n` (`0..10^12`).
pub fn cardinal(n: u64) -> Vec<Vec<String>> {
    if n >= 1_000_000_000_000 {
        return Vec::new();
    }
    if n < 1000 {
        let mut out = under_1000(n);
        if (100..200).contains(&n) {
            let extra: Vec<Vec<String>> = under_1000(n)
                .into_iter()
                .map(|mut w| {
                    w[0] = "a".to_owned();
                    w
                })
                .collect();
            out.extend(extra);
        }
        return out;
    }

    let mut outs: Vec<Vec<String>> = vec![Vec::new()];
    let mut rest = n;
    for &(val, name) in SCALES {
        if rest < val {
            continue;
        }
        let q = rest / val;
        rest %= val;
        let parts = under_1000(q);
        let mut next = Vec::new();
        for o in &outs {
            for p in &parts {
                let mut combined = o.clone();
                combined.extend(p.iter().cloned());
                combined.push(name.to_owned());
                next.push(combined);
            }
        }
        outs = next;
    }
    if (1000..2000).contains(&n) {
        let extra: Vec<Vec<String>> = outs
            .iter()
            .filter(|o| o.first().map(String::as_str) == Some("one"))
            .map(|o| {
                let mut v = o.clone();
                v[0] = "a".to_owned();
                v
            })
            .collect();
        outs.extend(extra);
    }
    if rest > 0 {
        let mut tail = under_1000(rest);
        if rest < 100 {
            let mut with_and = vec!["and".to_owned()];
            with_and.extend(under_100(rest));
            tail.push(with_and);
        }
        let mut next = Vec::new();
        for o in &outs {
            for t in &tail {
                let mut combined = o.clone();
                combined.extend(t.iter().cloned());
                next.push(combined);
            }
        }
        outs = next;
    }
    if (1100..10_000).contains(&n) && n % 1000 >= 100 && !(n / 100).is_multiple_of(10) {
        let r = n % 100;
        let mut base = under_100(n / 100);
        base.push("hundred".to_owned());
        let mut a = base.clone();
        if r > 0 {
            a.extend(under_100(r));
        }
        outs.push(a);
        if r > 0 {
            let mut b = base;
            b.push("and".to_owned());
            b.extend(under_100(r));
            outs.push(b);
        }
    }
    outs
}

fn year_forms(n: u64) -> Vec<Vec<String>> {
    if !(1100..=2099).contains(&n) {
        return Vec::new();
    }
    let hi = n / 100;
    let lo = n % 100;
    let mut out = under_100(hi);
    if lo == 0 {
        out.push("hundred".to_owned());
    } else if lo < 10 {
        out.push("oh".to_owned());
        out.push(ONES[lo as usize].to_owned());
    } else {
        out.extend(under_100(lo));
    }
    vec![out]
}

fn ordinal_of(mut words: Vec<String>) -> Vec<String> {
    if let Some(last) = words.last_mut() {
        let repl = match last.as_str() {
            "one" => "first".to_owned(),
            "two" => "second".to_owned(),
            "three" => "third".to_owned(),
            "five" => "fifth".to_owned(),
            "eight" => "eighth".to_owned(),
            "nine" => "ninth".to_owned(),
            "twelve" => "twelfth".to_owned(),
            s if s.ends_with('y') => format!("{}ieth", &s[..s.len() - 1]),
            s => format!("{s}th"),
        };
        *last = repl;
    }
    words
}

fn pluralize(w: &str) -> String {
    if let Some(stem) = w.strip_suffix('y') {
        format!("{stem}ies")
    } else if w.ends_with('x') || w.ends_with('s') || w.ends_with("ch") || w.ends_with("sh") {
        format!("{w}es")
    } else {
        format!("{w}s")
    }
}

fn cn4(n: u64) -> String {
    let d = [
        ((n / 1000) % 10) as usize,
        ((n / 100) % 10) as usize,
        ((n / 10) % 10) as usize,
        (n % 10) as usize,
    ];
    let units = ['千', '百', '十', '\0'];
    let mut s = String::new();
    let mut zero = false;
    for i in 0..4 {
        if d[i] == 0 {
            if !s.is_empty() {
                zero = true;
            }
            continue;
        }
        if zero {
            s.push('零');
            zero = false;
        }
        s.push(CN_DIGITS[d[i]]);
        if units[i] != '\0' {
            s.push(units[i]);
        }
    }
    s
}

/// Chinese spoken forms of `n` (`0..10^8`), including `两` variants.
pub fn chinese(n: u64) -> Vec<String> {
    if n >= 100_000_000 {
        return Vec::new();
    }
    if n == 0 {
        return vec!["零".to_owned()];
    }
    let hi = n / 10_000;
    let lo = n % 10_000;
    let mut s = String::new();
    if hi > 0 {
        s.push_str(&cn4(hi));
        s.push('万');
        if lo > 0 && lo < 1000 {
            s.push('零');
        }
    }
    if lo > 0 {
        s.push_str(&cn4(lo));
    }
    if let Some(stripped) = s.strip_prefix("一十") {
        s = format!("十{stripped}");
    }
    let mut out = vec![s.clone()];
    if s == "二" {
        out.push("两".to_owned());
    }
    // Replace 二 immediately before 千/百/万 with 两.
    let chars: Vec<char> = s.chars().collect();
    let mut liang = String::with_capacity(s.len());
    for i in 0..chars.len() {
        if chars[i] == '二'
            && chars
                .get(i + 1)
                .is_some_and(|next| matches!(next, '千' | '百' | '万'))
        {
            liang.push('两');
        } else {
            liang.push(chars[i]);
        }
    }
    if liang != s {
        out.push(liang);
    }
    out
}

fn char_tokens(s: &str) -> Vec<String> {
    s.chars().map(|c| c.to_string()).collect()
}

fn push_unique(out: &mut Vec<Vec<String>>, form: Vec<String>) {
    if form.is_empty() {
        return;
    }
    if !out.iter().any(|existing| existing == &form) {
        out.push(form);
    }
}

fn symbol_readings(sym: &str) -> Option<&'static [&'static [&'static str]]> {
    Some(match sym {
        "=" => &[&["equals"], &["is"], &["equal"], &["等", "于"]],
        "+" => &[&["plus"], &["加"]],
        "-" | "−" => &[&["minus"], &["减"]],
        "×" | "*" => &[&["times"], &["乘"], &["乘", "以"]],
        "÷" => &[&["divided", "by"], &["除", "以"]],
        "/" => &[&["over"], &["divided", "by"], &["除", "以"]],
        "<" => &[&["is", "less", "than"], &["less", "than"]],
        ">" => &[&["is", "greater", "than"], &["greater", "than"]],
        "≈" => &[&["is", "about"], &["approximately"]],
        _ => return None,
    })
}

fn strip_digits(s: &str) -> Option<u64> {
    let clean: String = s.chars().filter(|&c| c != ',').collect();
    if clean.is_empty() || !clean.chars().all(|c| c.is_ascii_digit()) {
        return None;
    }
    clean.parse::<u64>().ok()
}

/// Returns all normalised spoken-word sequences that `token` can be read aloud as.
/// The token's own normalised form (if non-empty) is always included first.
pub fn spoken_forms(token: &str) -> Vec<Vec<String>> {
    let self_norm = norm(token);
    let mut out: Vec<Vec<String>> = if self_norm.is_empty() {
        Vec::new()
    } else {
        vec![vec![self_norm]]
    };

    let t = token
        .trim()
        .trim_start_matches(['(', '"', '\'', '“', '（'])
        .trim_end_matches([
            ')', '"', '\'', '”', '.', ',', ';', ':', '!', '?', '，', '。', '！', '？', '：', '；',
            '、', '）',
        ])
        .replace('²', "^2")
        .replace('³', "^3");

    if t.is_empty() {
        return out;
    }

    // Mathematical symbols.
    if let Some(readings) = symbol_readings(&t) {
        for r in readings {
            push_unique(&mut out, r.iter().map(|s| (*s).to_owned()).collect());
        }
        return out;
    }

    // Powers: `x^2`, `3^4`, `a^n`.
    if let Some((base_str, exp_str)) = t.split_once('^')
        && !base_str.is_empty()
        && !exp_str.is_empty()
        && ((base_str.len() == 1 && base_str.chars().all(|c| c.is_ascii_alphabetic()))
            || base_str.chars().all(|c| c.is_ascii_digit()))
        && ((exp_str.len() == 1 && exp_str.chars().all(|c| c.is_ascii_alphabetic()))
            || exp_str.chars().all(|c| c.is_ascii_digit()))
    {
        let bases: Vec<Vec<String>> = if let Ok(n) = base_str.parse::<u64>() {
            cardinal(n)
        } else {
            vec![vec![base_str.to_ascii_lowercase()]]
        };
        let powers: Vec<Vec<String>> = match exp_str {
            "2" => vec![vec!["squared".to_owned()]],
            "3" => vec![vec!["cubed".to_owned()]],
            p if p.chars().all(|c| c.is_ascii_digit()) => {
                if let Ok(pn) = p.parse::<u64>()
                    && pn < 100
                {
                    let mut a = vec!["to".to_owned(), "the".to_owned()];
                    a.extend(ordinal_of(under_100(pn)));
                    let mut b = vec![
                        "to".to_owned(),
                        "the".to_owned(),
                        "power".to_owned(),
                        "of".to_owned(),
                    ];
                    b.extend(under_100(pn));
                    vec![a, b]
                } else {
                    Vec::new()
                }
            }
            p => vec![vec![
                "to".to_owned(),
                "the".to_owned(),
                p.to_ascii_lowercase(),
            ]],
        };
        for b in &bases {
            for p in &powers {
                let mut combined = b.clone();
                combined.extend(p.iter().cloned());
                push_unique(&mut out, combined);
            }
        }
        return out;
    }

    // Dollar currency: `$20,000` or `$1`.
    if let Some(rest) = t.strip_prefix('$') {
        let int_part = rest.split('.').next().unwrap_or(rest);
        if let Some(n) = strip_digits(int_part) {
            let unit = if n == 1 { "dollar" } else { "dollars" };
            for mut w in cardinal(n) {
                w.push(unit.to_owned());
                push_unique(&mut out, w);
            }
            return out;
        }
    }

    // Percentages: `15%`, `-3.5%`.
    if let Some(num_str) = t.strip_suffix('%')
        && !num_str.is_empty()
    {
        let num_norm = norm(num_str);
        for mut f in spoken_forms(num_str) {
            if f.join("") != num_norm {
                f.push("percent".to_owned());
                push_unique(&mut out, f);
            }
        }
        let abs_str = num_str.trim_start_matches(['-', '−']);
        if let Some(n) = strip_digits(abs_str) {
            for c in chinese(n) {
                push_unique(&mut out, char_tokens(&format!("百分之{c}")));
            }
        }
        return out;
    }

    // Negatives: `-5`, `−14.2`.
    if let Some(rest) = t.strip_prefix('-').or_else(|| t.strip_prefix('−'))
        && !rest.is_empty()
        && rest.chars().next().is_some_and(|c| c.is_ascii_digit())
    {
        let rest_norm = norm(rest);
        for f in spoken_forms(rest) {
            if f.join("") != rest_norm {
                let mut m = vec!["minus".to_owned()];
                m.extend(f.iter().cloned());
                push_unique(&mut out, m);
                let mut neg = vec!["negative".to_owned()];
                neg.extend(f);
                push_unique(&mut out, neg);
            }
        }
        if let Some(n) = strip_digits(rest) {
            for c in chinese(n) {
                push_unique(&mut out, char_tokens(&format!("负{c}")));
            }
        }
        return out;
    }

    // Simple fractions: `1/2`, `3/4`.
    if let Some((num_s, den_s)) = t.split_once('/')
        && let (Ok(a), Ok(b)) = (num_s.parse::<u64>(), den_s.parse::<u64>())
        && b > 0
        && b < 100
    {
        let (sg, pl) = match b {
            2 => (vec!["half".to_owned()], vec!["halves".to_owned()]),
            4 => (vec!["quarter".to_owned()], vec!["quarters".to_owned()]),
            _ => {
                let ord = ordinal_of(under_100(b));
                let mut ord_pl = ord.clone();
                if let Some(last) = ord_pl.last_mut() {
                    *last = pluralize(last);
                }
                (ord, ord_pl)
            }
        };
        for w in cardinal(a) {
            let mut f1 = w.clone();
            f1.extend(if a == 1 { sg.clone() } else { pl.clone() });
            push_unique(&mut out, f1);
            if a == 1 {
                let mut f2 = vec!["a".to_owned()];
                f2.extend(sg.clone());
                push_unique(&mut out, f2);
            }
            let mut f3 = w;
            f3.push("over".to_owned());
            f3.extend(under_100(b));
            push_unique(&mut out, f3);
        }
        return out;
    }

    // Ordinals: `1st`, `22nd`, `3rd`, `4th`.
    let lower = t.to_ascii_lowercase();
    for suffix in ["st", "nd", "rd", "th"] {
        if let Some(stem) = lower.strip_suffix(suffix)
            && !stem.is_empty()
            && stem.chars().all(|c| c.is_ascii_digit())
            && let Ok(n) = stem.parse::<u64>()
        {
            for w in cardinal(n) {
                push_unique(&mut out, ordinal_of(w));
            }
            return out;
        }
    }

    // Decimals: `3.14`.
    if let Some((int_s, frac_s)) = t.split_once('.')
        && !frac_s.is_empty()
        && frac_s.chars().all(|c| c.is_ascii_digit())
        && let Some(n) = strip_digits(int_s)
    {
        let frac_en: Vec<String> = frac_s
            .bytes()
            .map(|b| ONES[(b - b'0') as usize].to_owned())
            .collect();
        for mut w in cardinal(n) {
            w.push("point".to_owned());
            w.extend(frac_en.iter().cloned());
            push_unique(&mut out, w);
        }
        let frac_zh: String = frac_s
            .bytes()
            .map(|b| CN_DIGITS[(b - b'0') as usize])
            .collect();
        for c in chinese(n) {
            push_unique(&mut out, char_tokens(&format!("{c}点{frac_zh}")));
        }
        return out;
    }

    // Plain integer, optional thousands commas, plural `s`/`'s` (`1990s`, `5s`), or letter suffix (`3x`).
    let digit_end = t
        .bytes()
        .take_while(|&b| b.is_ascii_digit() || b == b',')
        .count();
    if digit_end > 0 {
        let num_part = &t[..digit_end];
        let rest = &t[digit_end..];
        if let Some(n) = strip_digits(num_part) {
            let digits_clean: String = num_part.chars().filter(|&c| c != ',').collect();
            let mut forms = cardinal(n);
            if digits_clean.len() == 4 {
                forms.extend(year_forms(n));
            }
            let mut zh_forms: Vec<Vec<String>> =
                chinese(n).into_iter().map(|s| char_tokens(&s)).collect();
            if digits_clean.len() == 4 {
                let digit_by_digit: Vec<String> = digits_clean
                    .bytes()
                    .map(|b| CN_DIGITS[(b - b'0') as usize].to_string())
                    .collect();
                zh_forms.push(digit_by_digit);
            }

            if rest.is_empty() {
                for f in forms {
                    push_unique(&mut out, f);
                }
                for f in zh_forms {
                    push_unique(&mut out, f);
                }
            } else if rest.eq_ignore_ascii_case("s") || rest.eq_ignore_ascii_case("'s") {
                for mut f in forms {
                    if let Some(last) = f.last_mut() {
                        *last = pluralize(last);
                    }
                    push_unique(&mut out, f);
                }
            } else if rest.chars().all(|c| c.is_ascii_alphabetic()) {
                let suf = rest.to_ascii_lowercase();
                for mut f in forms.into_iter().chain(zh_forms) {
                    f.push(suf.clone());
                    push_unique(&mut out, f);
                }
            }
        }
    }

    out
}
