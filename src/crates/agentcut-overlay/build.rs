// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Embeds curated M5 built-in overlay assets (Noto Lottie, Fluent APNG,
//! Iconify SVG icon sets) into `agentcut-overlay` at compile time.

use std::collections::BTreeSet;
use std::env;
use std::fs;
use std::path::PathBuf;

fn main() {
    let manifest_dir = PathBuf::from(env::var("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR"));
    let assets_dir = manifest_dir.join("assets");
    let manifest_path = assets_dir.join("manifest.json");

    println!("cargo:rerun-if-changed={}", manifest_path.display());

    let manifest_str = fs::read_to_string(&manifest_path)
        .unwrap_or_else(|e| panic!("failed to read {}: {e}", manifest_path.display()));

    let mut files = BTreeSet::new();
    // Extract every `"asset": "..."` relative file path (stripping `#icon-name` fragments).
    for line in manifest_str.lines() {
        let trimmed = line.trim();
        if let Some(rest) = trimmed.strip_prefix("\"asset\":") {
            let val = rest.trim().trim_end_matches(',').trim();
            if let Some(inner) = val.strip_prefix('"').and_then(|s| s.strip_suffix('"')) {
                let rel = inner.split('#').next().unwrap_or(inner);
                if !rel.is_empty() {
                    files.insert(rel.to_owned());
                }
            }
        }
    }

    let mut code = String::new();
    code.push_str(&format!(
        "pub const MANIFEST_JSON: &str = include_str!({:?});\n",
        manifest_path.to_string_lossy()
    ));
    code.push_str("pub fn builtin_bytes(rel: &str) -> Option<&'static [u8]> {\n    match rel {\n");
    for rel in &files {
        let abs = assets_dir.join(rel);
        println!("cargo:rerun-if-changed={}", abs.display());
        assert!(
            abs.is_file(),
            "built-in overlay asset missing: {}",
            abs.display()
        );
        code.push_str(&format!(
            "        {:?} => Some(include_bytes!({:?})),\n",
            rel,
            abs.to_string_lossy()
        ));
    }
    code.push_str("        _ => None,\n    }\n}\n");

    let out_dir = PathBuf::from(env::var("OUT_DIR").expect("OUT_DIR"));
    fs::write(out_dir.join("builtin_assets.rs"), code).expect("write builtin_assets.rs");
}
