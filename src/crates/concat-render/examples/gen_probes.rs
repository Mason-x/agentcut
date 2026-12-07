// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Generates GPU-verified `fixtures.toml` probe files for every non-`concat.*`
//! built-in package (`gl.*`, `kdenlive.*`, `daedal.*`) on the active GPU adapter.

use std::collections::BTreeMap;
use std::fmt::Write as _;
use std::path::PathBuf;

use concat_effects::{At, Catalogue, Package};
use concat_render::WgpuCompositor;

fn fmt_vec4(v: [f32; 4]) -> String {
    format!("[{:.5}, {:.5}, {:.5}, {:.5}]", v[0], v[1], v[2], v[3])
}

fn check_finite(id: &str, label: &str, v: [f32; 4]) -> bool {
    if v.iter().all(|c| c.is_finite()) {
        true
    } else {
        eprintln!("NON-FINITE OUTPUT: {id} ({label}) -> {v:?}");
        false
    }
}

fn probe_filter(gpu: &mut WgpuCompositor, pkg: &Package) -> Result<String, String> {
    let mut out = String::new();
    let cases: &[(&str, [f32; 4], BTreeMap<String, f64>)] = &[
        ("default", [0.25, 0.45, 0.70, 1.0], BTreeMap::new()),
        ("warm-mid", [0.75, 0.20, 0.15, 1.0], BTreeMap::new()),
        (
            "zero-intensity",
            [0.25, 0.45, 0.70, 1.0],
            BTreeMap::from([("intensity".to_owned(), 0.0)]),
        ),
    ];
    for (name, input, params) in cases {
        let pass = pkg
            .pass(params, None)
            .ok_or_else(|| format!("{}: missing shader pass", pkg.id()))?;
        let got = gpu
            .probe(&[pass], *input, 8, 0.0)
            .ok_or_else(|| format!("{}: GPU probe failed for {name}", pkg.id()))?;
        if !check_finite(pkg.id(), name, got) {
            return Err(format!("{}: non-finite at {name}", pkg.id()));
        }
        writeln!(out, "[[probe]]").unwrap();
        writeln!(out, "name = {name:?}").unwrap();
        if !params.is_empty() {
            let pairs: Vec<String> = params.iter().map(|(k, v)| format!("{k} = {v}")).collect();
            writeln!(out, "params = {{ {} }}", pairs.join(", ")).unwrap();
        }
        writeln!(out, "input = {}", fmt_vec4(*input)).unwrap();
        writeln!(out, "expect = {}", fmt_vec4(got)).unwrap();
        writeln!(out).unwrap();
    }
    Ok(out)
}

fn probe_transition(gpu: &mut WgpuCompositor, pkg: &Package) -> Result<String, String> {
    let mut out = String::new();
    let from = [0.80f32, 0.20, 0.15, 1.0];
    let to = [0.15f32, 0.50, 0.85, 1.0];
    let shader = pkg
        .transition()
        .ok_or_else(|| format!("{}: missing transition shader", pkg.id()))?;

    let mut runs: Vec<(String, At, BTreeMap<String, f64>, f32)> =
        vec![("default".to_owned(), At::Default, BTreeMap::new(), 0.5)];
    if !pkg.manifest.params.is_empty() {
        runs.push(("min".to_owned(), At::Min, BTreeMap::new(), 0.5));
        runs.push(("max".to_owned(), At::Max, BTreeMap::new(), 0.5));
    }
    runs.push(("start".to_owned(), At::Default, BTreeMap::new(), 0.0));
    runs.push(("end".to_owned(), At::Default, BTreeMap::new(), 1.0));

    if pkg.id() == "kdenlive.luma-wipe" {
        runs.push((
            "clock-mid".to_owned(),
            At::Default,
            BTreeMap::from([("luma".to_owned(), 4.0)]),
            0.5,
        ));
        runs.push((
            "radial-inverted".to_owned(),
            At::Default,
            BTreeMap::from([("luma".to_owned(), 11.0), ("invert".to_owned(), 1.0)]),
            0.5,
        ));
    }

    for (name, at, extra, progress) in runs {
        let mut set = pkg.params_at(at);
        set.extend(extra.clone());
        let resolved = pkg.resolve(&set);
        let pass = shader.pass(
            &resolved,
            &pkg.manifest.params,
            progress,
            pkg.lut().cloned(),
            pkg.luma().cloned(),
        );
        let got = gpu
            .probe_transition(&pass, from, to, 8, 0.0)
            .ok_or_else(|| format!("{}: GPU transition probe failed for {name}", pkg.id()))?;
        if !check_finite(pkg.id(), &name, got) {
            return Err(format!("{}: non-finite at {name}", pkg.id()));
        }
        writeln!(out, "[[probe]]").unwrap();
        writeln!(out, "name = {name:?}").unwrap();
        match at {
            At::Default => {}
            At::Min => writeln!(out, "at = \"min\"").unwrap(),
            At::Max => writeln!(out, "at = \"max\"").unwrap(),
        }
        if !extra.is_empty() {
            let pairs: Vec<String> = extra.iter().map(|(k, v)| format!("{k} = {v}")).collect();
            writeln!(out, "params = {{ {} }}", pairs.join(", ")).unwrap();
        }
        writeln!(out, "input = {}", fmt_vec4(from)).unwrap();
        writeln!(out, "to = {}", fmt_vec4(to)).unwrap();
        writeln!(out, "progress = {progress}").unwrap();
        writeln!(out, "expect = {}", fmt_vec4(got)).unwrap();
        writeln!(out).unwrap();
    }
    Ok(out)
}

fn main() {
    let packages_root =
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../concat-effects/packages");
    let mut gpu = WgpuCompositor::new().expect("GPU adapter required to generate probes");
    let catalogue = Catalogue::builtin();
    let mut written = 0usize;
    let mut errors = Vec::new();

    for pkg in catalogue.packages() {
        if pkg.id().starts_with("concat.") {
            continue;
        }
        let result = if pkg.transition().is_some() {
            probe_transition(&mut gpu, pkg)
        } else if pkg.shader().is_some() {
            probe_filter(&mut gpu, pkg)
        } else {
            continue;
        };
        match result {
            Ok(toml_text) => {
                let path = packages_root.join(pkg.id()).join("fixtures.toml");
                std::fs::write(&path, toml_text)
                    .unwrap_or_else(|err| panic!("failed to write {}: {err}", path.display()));
                written += 1;
            }
            Err(err) => errors.push(err),
        }
    }

    println!(
        "Generated probes for {written} packages ({} errors)",
        errors.len()
    );
    for err in &errors {
        eprintln!("ERROR: {err}");
    }
    assert!(errors.is_empty(), "probe generation encountered errors");
}
