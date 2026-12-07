// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Licence policy and provenance validation for effect, transition, and look packages.
//!
//! By default, an asset package is admitted only if its licence permits
//! commercial use and modification without share-alike: CC0 and public domain,
//! CC BY with a named author, MIT, BSD, Apache-2.0, ISC, and OFL. Non-commercial
//! (NC), no-derivatives (ND), share-alike (SA), copyleft-on-assets, and unknown
//! or missing licences are rejected.
//!
//! First-party `concat.*` packages shipped with the engine without an explicit
//! `[licence]` table are covered by the engine's own `AGPL-3.0-or-later` licence
//! and are reported as such by [`effective_licence`].

use std::fmt;

use crate::catalogue::{BUILTIN_AUTHOR, Package};
use crate::manifest::Licence;

/// SPDX identifiers admitted for asset packages under the default policy.
pub const ALLOWED_SPDX: &[&str] = &[
    "CC0-1.0",
    "Unlicense",
    "0BSD",
    "MIT-0",
    "MIT",
    "BSD-2-Clause",
    "BSD-3-Clause",
    "Apache-2.0",
    "ISC",
    "OFL-1.1",
    "CC-BY-3.0",
    "CC-BY-4.0",
];

/// Attribution licences that require a concrete, named author.
const ATTRIBUTION_SPDX: &[&str] = &["CC-BY-3.0", "CC-BY-4.0"];

/// Author strings treated as missing attribution for CC BY licences.
const ANONYMOUS_AUTHORS: &[&str] = &[
    "unknown",
    "anonymous",
    "anon",
    "deleted member",
    "deleted user",
    "n/a",
    "none",
];

/// A policy violation found on a package's licence metadata.
#[derive(Clone, PartialEq, Eq, Debug)]
pub struct LicenceViolation {
    /// The offending package id.
    pub package_id: String,
    /// Human-readable reason the licence was rejected.
    pub reason: String,
}

impl fmt::Display for LicenceViolation {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{}: {}", self.package_id, self.reason)
    }
}

impl std::error::Error for LicenceViolation {}

/// Returns whether `date` is a valid `YYYY-MM-DD` calendar date.
pub fn is_valid_iso_date(date: &str) -> bool {
    let bytes = date.as_bytes();
    if bytes.len() != 10 || bytes[4] != b'-' || bytes[7] != b'-' {
        return false;
    }
    let year: u32 = match date[0..4].parse() {
        Ok(y) if (1970..=2100).contains(&y) => y,
        _ => return false,
    };
    let month: u32 = match date[5..7].parse() {
        Ok(m) if (1..=12).contains(&m) => m,
        _ => return false,
    };
    let max_day = match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 => {
            let leap =
                (year.is_multiple_of(4) && !year.is_multiple_of(100)) || year.is_multiple_of(400);
            if leap { 29 } else { 28 }
        }
        _ => return false,
    };
    matches!(date[8..10].parse::<u32>(), Ok(d) if (1..=max_day).contains(&d))
}

/// Validates a `[licence]` table against the default asset licence policy.
pub fn check_licence(package_id: &str, licence: &Licence) -> Result<(), LicenceViolation> {
    let fail = |reason: String| LicenceViolation {
        package_id: package_id.to_owned(),
        reason,
    };

    let spdx = licence.spdx.trim();
    if spdx.is_empty() {
        return Err(fail("licence spdx is empty (unknown licence)".to_owned()));
    }

    let upper = spdx.to_ascii_uppercase();
    if upper.contains("-NC") || upper.ends_with("NC") && upper.starts_with("CC-") {
        return Err(fail(format!(
            "disallowed non-commercial (NC) licence `{spdx}`"
        )));
    }
    if upper.contains("-ND") || upper.ends_with("ND") && upper.starts_with("CC-") {
        return Err(fail(format!(
            "disallowed no-derivatives (ND) licence `{spdx}`"
        )));
    }
    if upper.contains("-SA") || upper.ends_with("SA") && upper.starts_with("CC-") {
        return Err(fail(format!(
            "disallowed share-alike (SA) licence `{spdx}`"
        )));
    }
    if upper.contains("GPL") || upper.starts_with("MPL-") {
        return Err(fail(format!(
            "disallowed copyleft licence `{spdx}` for asset package"
        )));
    }
    if !ALLOWED_SPDX.contains(&spdx) {
        return Err(fail(format!(
            "unknown or disallowed SPDX licence `{spdx}` (allowed: {})",
            ALLOWED_SPDX.join(", ")
        )));
    }

    if ATTRIBUTION_SPDX.contains(&spdx) {
        let author = licence.author.trim();
        let lower = author.to_ascii_lowercase();
        if author.is_empty() || ANONYMOUS_AUTHORS.contains(&lower.as_str()) {
            return Err(fail(format!(
                "licence `{spdx}` requires a named author (got `{author}`)"
            )));
        }
    }

    if licence.source.trim().is_empty() {
        return Err(fail("licence `source` is empty".to_owned()));
    }
    if licence.evidence.trim().is_empty() {
        return Err(fail("licence `evidence` is empty".to_owned()));
    }
    if !is_valid_iso_date(licence.checked.trim()) {
        return Err(fail(format!(
            "licence `checked` date `{}` must be YYYY-MM-DD",
            licence.checked
        )));
    }

    Ok(())
}

/// Validates a package against the catalogue licence policy.
///
/// First-party built-in `concat.*` packages without an explicit `[licence]`
/// table inherit the engine's own licence and pass. Every other package
/// (including all third-party built-ins such as `gl.*`, `kdenlive.*`,
/// `daedal.*`) must carry a valid `[licence]` table passing [`check_licence`].
pub fn check_package(package: &Package) -> Result<(), LicenceViolation> {
    if let Some(licence) = &package.manifest.licence {
        return check_licence(package.id(), licence);
    }
    let first_party_builtin = package.folder.is_none()
        && package
            .id()
            .split_once('.')
            .is_some_and(|(author, _)| author == BUILTIN_AUTHOR);
    if first_party_builtin {
        return Ok(());
    }
    Err(LicenceViolation {
        package_id: package.id().to_owned(),
        reason: "missing [licence] metadata (unknown licence)".to_owned(),
    })
}

/// Returns the effective licence metadata for API/MCP reporting.
///
/// Uses the package's explicit `[licence]` table when present, or the
/// first-party Concat engine licence for built-in `concat.*` packages.
pub fn effective_licence(package: &Package) -> Option<Licence> {
    if let Some(licence) = &package.manifest.licence {
        return Some(licence.clone());
    }
    let first_party_builtin = package.folder.is_none()
        && package
            .id()
            .split_once('.')
            .is_some_and(|(author, _)| author == BUILTIN_AUTHOR);
    if first_party_builtin {
        return Some(Licence {
            spdx: "AGPL-3.0-or-later".to_owned(),
            author: "Jareer Abdullah and Concat contributors".to_owned(),
            source: "https://github.com/jub0t/Concat".to_owned(),
            evidence: "LICENSE (first-party Concat engine package)".to_owned(),
            checked: "2026-12-07".to_owned(),
        });
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sample(spdx: &str) -> Licence {
        Licence {
            spdx: spdx.to_owned(),
            author: "Jane Doe".to_owned(),
            source: "https://example.com/asset".to_owned(),
            evidence: "LICENSE.txt".to_owned(),
            checked: "2026-12-07".to_owned(),
        }
    }

    #[test]
    fn allowed_spdx_licences_pass() {
        for spdx in ALLOWED_SPDX {
            check_licence("test.asset", &sample(spdx)).unwrap_or_else(|err| {
                panic!("expected `{spdx}` to pass, got: {err}");
            });
        }
    }

    #[test]
    fn nc_nd_sa_copyleft_and_unknown_licences_are_rejected() {
        for (spdx, needle) in [
            ("CC-BY-NC-4.0", "non-commercial"),
            ("CC-BY-NC-SA-3.0", "non-commercial"),
            ("CC-BY-ND-4.0", "no-derivatives"),
            ("CC-BY-SA-4.0", "share-alike"),
            ("GPL-3.0-only", "copyleft"),
            ("LGPL-2.1-or-later", "copyleft"),
            ("AGPL-3.0-or-later", "copyleft"),
            ("MPL-2.0", "copyleft"),
            ("Proprietary", "unknown or disallowed"),
            ("UNKNOWN", "unknown or disallowed"),
            ("", "empty"),
        ] {
            let err = check_licence("test.asset", &sample(spdx))
                .expect_err(&format!("expected `{spdx}` to be rejected"));
            assert!(
                err.reason.contains(needle),
                "for `{spdx}` expected `{needle}` in `{}`",
                err.reason
            );
        }
    }

    #[test]
    fn cc_by_requires_a_named_author() {
        for author in ["", "   ", "Unknown", "Deleted member", "anonymous"] {
            let mut lic = sample("CC-BY-4.0");
            lic.author = author.to_owned();
            let err = check_licence("test.asset", &lic).expect_err("missing author");
            assert!(err.reason.contains("named author"), "{err}");
        }
        let mut cc0 = sample("CC0-1.0");
        cc0.author = String::new();
        assert!(
            check_licence("test.asset", &cc0).is_ok(),
            "CC0 does not require an author"
        );
    }

    #[test]
    fn provenance_fields_and_checked_date_are_validated() {
        let mut no_source = sample("MIT");
        no_source.source = "  ".to_owned();
        assert!(check_licence("test.asset", &no_source).is_err());

        let mut no_evidence = sample("MIT");
        no_evidence.evidence = String::new();
        assert!(check_licence("test.asset", &no_evidence).is_err());

        for bad_date in ["", "2026-13-01", "2026-02-29", "2026/12/07", "today"] {
            let mut lic = sample("MIT");
            lic.checked = bad_date.to_owned();
            assert!(
                check_licence("test.asset", &lic).is_err(),
                "expected `{bad_date}` to fail"
            );
        }
        assert!(is_valid_iso_date("2024-02-29"));
        assert!(!is_valid_iso_date("2026-02-29"));
    }

    #[test]
    fn missing_licence_is_rejected_on_non_concat_package() {
        let package = Package::from_sources(
            "format = 2\n[effect]\nid = \"thirdparty.look\"\nname = \"Look\"\nkind = \"effect\"\n[wgsl]\nentry = \"effect.wgsl\"\n",
            None,
            Some("fn effect(uv: vec2<f32>) -> vec4<f32> { return sample(uv); }"),
        )
        .expect("loads");
        let err = check_package(&package).expect_err("missing licence");
        assert!(err.reason.contains("missing [licence]"), "{err}");
    }
}
