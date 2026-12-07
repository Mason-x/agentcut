// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Jareer Abdullah and Concat contributors

//! Looks made from `.cube` tables.
//!
//! A table from a grading tool becomes a package folder of its own: a
//! manifest, a shader that reads the table and nothing else, and the table
//! beside them. The package is a look - a filter, mixed by intensity - drawn
//! on the GPU in the space its table was made for: the display encoding, for
//! nearly every table there is (a creative look, or a camera's log to Rec.
//! 709 over footage read as it was recorded), or log for a table made for
//! ACEScct. Either way a level past the table's ends is carried on past
//! them (`look()` in the shader prelude), so a highlight keeps its place
//! above the table's white.
//!
//! Earlier builds made a format 1 package of a table, run through the
//! wrapper that hands it the gamma-encoded picture; [`upgrade`] rewrites
//! those onto the format 2 look, the same table read the same way on SDR.

use std::path::Path;

use crate::manifest::{Kind, Licence, Manifest, Space};

/// What a look's table is called in its folder.
pub const TABLE: &str = "look.cube";

/// The shader every look made from a table runs.
pub const SHADER: &str = "// The table, carried past its ends, and nothing else; the host mixes it\n\
    // by intensity.\n\
    fn effect(uv: vec2<f32>) -> vec4<f32> {\n    let c = sample(uv);\n    return vec4<f32>(look(c.rgb), c.a);\n}\n";

/// The shader earlier builds wrote for a table, as it reads with its
/// comments and spacing taken out.
const FORMAT_1_SHADER: &str =
    "fneffect(uv:vec2<f32>)->vec4<f32>{letc=sample(uv);returnvec4<f32>(lut(c.rgb),c.a);}";

/// The space a table is read in: log for one made for ACEScct, which its
/// file's name or its title says, and the display encoding for the rest.
pub fn space_of(path: &Path, table: &str) -> Space {
    let title = table
        .lines()
        .find_map(|line| line.trim().strip_prefix("TITLE"))
        .unwrap_or("");
    let name = path
        .file_stem()
        .map(|stem| stem.to_string_lossy().into_owned())
        .unwrap_or_default();
    let said = |text: &str| text.to_ascii_lowercase().contains("acescct");
    if said(&name) || said(title) {
        Space::Log
    } else {
        Space::Display
    }
}

/// Optional metadata when importing a `.cube` look-up table.
#[derive(Clone, Debug, Default)]
pub struct ImportOptions {
    /// Display name for the package (also determines the `user.<slug>` id);
    /// defaults to the file stem.
    pub name: Option<String>,
    /// Working space (`Display` or `Log`); auto-detected from the file name
    /// and `TITLE` when `None`.
    pub space: Option<Space>,
    /// Asset family for de-duplication and stylistic grouping.
    pub family: Option<String>,
    /// Semantic tags describing editorial intent.
    pub semantics: Vec<String>,
    /// Provenance and licence metadata; validated against
    /// [`crate::licence::check_licence`] when provided.
    pub licence: Option<Licence>,
}

/// The manifest of the look `id`, called `name`, reading the table `file`
/// in `space`.
pub fn manifest(id: &str, name: &str, file: &str, space: Space) -> String {
    manifest_with_options(id, name, file, space, &ImportOptions::default())
}

/// The manifest of the look `id` with optional `family`, `semantics`, and `[licence]`.
pub fn manifest_with_options(
    id: &str,
    name: &str,
    file: &str,
    space: Space,
    options: &ImportOptions,
) -> String {
    let space = match space {
        Space::Log => "log",
        Space::Linear | Space::Display => "display",
    };
    let mut out = format!(
        "format = 2\n\n[effect]\nid = \"{id}\"\nname = {name:?}\nkind = \"filter\"\ncategory = \"Imported\"\n\
         description = \"A look imported from a .cube table.\"\n"
    );
    if let Some(family) = options
        .family
        .as_deref()
        .map(str::trim)
        .filter(|s| !s.is_empty())
    {
        out.push_str(&format!("family = {family:?}\n"));
    }
    let semantics: Vec<&str> = options
        .semantics
        .iter()
        .map(String::as_str)
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .collect();
    if !semantics.is_empty() {
        let items: Vec<String> = semantics.iter().map(|s| format!("{s:?}")).collect();
        out.push_str(&format!("semantics = [{}]\n", items.join(", ")));
    }
    if let Some(licence) = &options.licence {
        out.push_str(&format!(
            "\n[licence]\nspdx = {:?}\nauthor = {:?}\nsource = {:?}\nevidence = {:?}\nchecked = {:?}\n",
            licence.spdx.trim(),
            licence.author.trim(),
            licence.source.trim(),
            licence.evidence.trim(),
            licence.checked.trim(),
        ));
    }
    out.push_str(&format!(
        "\n[lut]\nfile = {file:?}\n\n[wgsl]\nentry = \"effect.wgsl\"\nspace = \"{space}\"\n"
    ));
    out
}

/// Makes a package folder under `dir` from the table at `path`, and
/// returns the package's id: `user.` and the file's name, slugged. A second
/// import of the same name replaces the first.
pub fn import(dir: &Path, path: &Path) -> Result<String, String> {
    import_with_options(dir, path, &ImportOptions::default())
}

/// [`import`] with optional display name, colour space override, `family`,
/// `semantics`, and `[licence]` metadata (validated against the asset licence
/// policy before writing anything to disk).
pub fn import_with_options(
    dir: &Path,
    path: &Path,
    options: &ImportOptions,
) -> Result<String, String> {
    let stem = path
        .file_stem()
        .map(|stem| stem.to_string_lossy().into_owned())
        .unwrap_or_default();
    let display_name = options
        .name
        .as_deref()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| stem.trim());
    let slug_source = if display_name.is_empty() {
        "look"
    } else {
        display_name
    };
    let mut slug: String = slug_source
        .to_lowercase()
        .chars()
        .map(|c| if c.is_ascii_alphanumeric() { c } else { '-' })
        .collect::<String>()
        .split('-')
        .filter(|part| !part.is_empty())
        .collect::<Vec<_>>()
        .join("-");
    if slug.is_empty() {
        slug = "look".to_owned();
    }
    let id = format!("user.{slug}");
    if let Some(licence) = &options.licence {
        crate::licence::check_licence(&id, licence).map_err(|err| err.to_string())?;
    }
    let text = std::fs::read_to_string(path).map_err(|error| error.to_string())?;
    // A byte-order mark would hide a `TITLE` on the first line from `space_of`.
    let text = text.strip_prefix('\u{feff}').unwrap_or(&text);
    crate::cube::parse(text)?;
    let space = options.space.unwrap_or_else(|| space_of(path, text));
    let final_name = if display_name.is_empty() {
        slug.as_str()
    } else {
        display_name
    };
    let written = manifest_with_options(&id, final_name, TABLE, space, options);
    let folder = dir.join(&id);
    std::fs::create_dir_all(&folder).map_err(|error| error.to_string())?;
    std::fs::write(folder.join("effect.toml"), written).map_err(|error| error.to_string())?;
    std::fs::write(folder.join("effect.wgsl"), SHADER).map_err(|error| error.to_string())?;
    std::fs::write(folder.join(TABLE), text).map_err(|error| error.to_string())?;
    // A still an earlier import drew for this name: the card drawn from the
    // package's own shader replaces it.
    let _ = std::fs::remove_file(folder.join("preview.png"));
    Ok(id)
}

/// Rewrites every look an earlier build made from a table in `dir` onto
/// the format 2 look, in the display encoding it was read in, and returns
/// their ids. A look is known by its shape - a filter of the user's with a
/// table, no knobs, and the one-line shader the import wrote - so a package
/// someone wrote by hand is left alone, and a look already rewritten is not
/// touched again. One whose folder cannot be written keeps loading as it
/// was.
pub fn upgrade(dir: &Path) -> Vec<String> {
    let Ok(folders) = crate::catalogue::package_folders(dir) else {
        return Vec::new();
    };
    let mut upgraded = Vec::new();
    for folder in folders {
        let read = |name: &str| std::fs::read_to_string(folder.join(name)).ok();
        let (Some(text), Some(shader)) = (read("effect.toml"), read("effect.wgsl")) else {
            continue;
        };
        let Ok(old) = Manifest::parse(&text) else {
            continue;
        };
        let chained = old
            .ffmpeg
            .as_ref()
            .is_none_or(|ffmpeg| ffmpeg.chain == "lut3d=file={lut}" && ffmpeg.lets.is_empty());
        let Some(table) = &old.lut else {
            continue;
        };
        let imported = !old.scene_linear()
            && old.effect.kind == Kind::Filter
            && old.effect.id.starts_with("user.")
            && old.params.is_empty()
            && old.wgsl.is_some()
            && chained
            && bare(&shader) == FORMAT_1_SHADER;
        if !imported {
            continue;
        }
        let written = manifest(
            &old.effect.id,
            &old.effect.name,
            &table.file,
            Space::Display,
        );
        let wrote = std::fs::write(folder.join("effect.wgsl"), SHADER)
            .and_then(|()| std::fs::write(folder.join("effect.toml"), written));
        if wrote.is_ok() {
            let _ = std::fs::remove_file(folder.join("preview.png"));
            upgraded.push(old.effect.id.clone());
        }
    }
    upgraded
}

/// A shader's text with its comments and whitespace taken out: what two
/// spellings of one shader have in common.
fn bare(shader: &str) -> String {
    shader
        .lines()
        .map(|line| line.split("//").next().unwrap_or(""))
        .flat_map(str::chars)
        .filter(|c| !c.is_whitespace())
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::catalogue::{Catalogue, Package};

    fn scratch(name: &str) -> std::path::PathBuf {
        let dir = std::env::temp_dir().join(format!("concat-looks-{}-{name}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).expect("a scratch folder");
        dir
    }

    fn table(title: &str) -> String {
        let mut text = format!("TITLE \"{title}\"\nLUT_3D_SIZE 2\n");
        for b in 0..2 {
            for g in 0..2 {
                for r in 0..2 {
                    text.push_str(&format!("{r} {} {b}\n", g as f32 * 0.5));
                }
            }
        }
        text
    }

    /// An imported table is a format 2 look that loads, reads its table in
    /// the display encoding or, for one made for ACEScct, in log, and
    /// carries a level past the table's ends.
    #[test]
    fn a_table_imports_as_a_format_2_look() {
        let dir = scratch("import");
        let source = dir.join("Teal & Orange v2.cube");
        std::fs::write(&source, table("Teal")).expect("a table");
        let looks = dir.join("looks");
        let id = import(&looks, &source).expect("imports");
        assert_eq!(id, "user.teal-orange-v2");
        let package = Package::from_folder(&looks.join(&id)).expect("loads");
        assert!(package.manifest.scene_linear());
        assert_eq!(package.manifest.effect.name, "Teal & Orange v2");
        assert_eq!(
            package.manifest.wgsl.as_ref().map(|wgsl| wgsl.space),
            Some(Space::Display)
        );
        assert!(
            package
                .shader()
                .is_some_and(|shader| shader.source().contains("look(c.rgb)"))
        );
        assert_eq!(package.lut().map(|lut| lut.size), Some(2));

        let log = dir.join("Film.cube");
        std::fs::write(&log, table("Film emulation ACEScct")).expect("a table");
        let id = import(&looks, &log).expect("imports");
        let package = Package::from_folder(&looks.join(&id)).expect("loads");
        assert_eq!(
            package.manifest.wgsl.as_ref().map(|wgsl| wgsl.space),
            Some(Space::Log)
        );
        assert!(import(&looks, &dir.join("missing.cube")).is_err());
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// A table saved with a byte-order mark still has its title read for
    /// the space, and its package keeps the table without the mark.
    #[test]
    fn a_table_with_a_byte_order_mark_imports() {
        let dir = scratch("bom");
        let source = dir.join("Grade.cube");
        std::fs::write(&source, format!("\u{feff}{}", table("Grade ACEScct"))).expect("a table");
        let looks = dir.join("looks");
        let id = import(&looks, &source).expect("imports");
        let package = Package::from_folder(&looks.join(&id)).expect("loads");
        assert_eq!(
            package.manifest.wgsl.as_ref().map(|wgsl| wgsl.space),
            Some(Space::Log)
        );
        let kept = std::fs::read_to_string(looks.join(&id).join(TABLE)).expect("the table");
        assert!(kept.starts_with("TITLE"), "{kept:?}");
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// A look an earlier build imported is rewritten onto the format 2 look,
    /// once; a package of the same shape written by hand with anything
    /// more in it is left as it was, and is refused at load.
    #[test]
    fn an_earlier_import_is_rewritten_once() {
        let dir = scratch("upgrade");
        let write = |id: &str, shader: &str, chain: bool| {
            let folder = dir.join(id);
            std::fs::create_dir_all(&folder).expect("a folder");
            let chain = if chain {
                "[ffmpeg]\nchain = \"lut3d=file={lut}\"\n\n"
            } else {
                ""
            };
            std::fs::write(
                folder.join("effect.toml"),
                format!(
                    "format = 1\n\n[effect]\nid = \"{id}\"\nname = \"Old\"\nkind = \"filter\"\n\
                     category = \"Imported\"\ndescription = \"A look imported from a .cube table.\"\n\n\
                     [lut]\nfile = \"look.cube\"\n\n{chain}[wgsl]\nentry = \"effect.wgsl\"\n"
                ),
            )
            .expect("a manifest");
            std::fs::write(folder.join("effect.wgsl"), shader).expect("a shader");
            std::fs::write(folder.join(TABLE), table("Old")).expect("a table");
            std::fs::write(folder.join("preview.png"), b"old").expect("a still");
        };
        let imported = "// The table, and nothing else; the host mixes it by intensity.\n\
            fn effect(uv: vec2<f32>) -> vec4<f32> {\n    let c = sample(uv);\n    return vec4<f32>(lut(c.rgb), c.a);\n}\n";
        write("user.old", imported, true);
        write(
            "user.older",
            "fn effect(uv: vec2<f32>) -> vec4<f32> { let c = sample(uv); return vec4<f32>(lut(c.rgb), c.a); }",
            false,
        );
        write(
            "user.mine",
            "fn effect(uv: vec2<f32>) -> vec4<f32> { let c = sample(uv); return vec4<f32>(lut(c.rgb) * 0.9, c.a); }",
            true,
        );
        let mut upgraded = upgrade(&dir);
        upgraded.sort();
        assert_eq!(upgraded, ["user.old", "user.older"]);
        assert!(upgrade(&dir).is_empty(), "once");
        let package = Package::from_folder(&dir.join("user.old")).expect("loads");
        assert!(package.manifest.scene_linear());
        assert_eq!(package.manifest.effect.name, "Old");
        assert!(package.manifest.ffmpeg.is_none());
        assert!(!dir.join("user.old").join("preview.png").exists());
        // A package of someone's own is left as it was - and, a format 1
        // picture, is no longer drawn.
        let mine = Package::from_folder(&dir.join("user.mine")).expect_err("format 1");
        assert!(mine.to_string().contains("format 1"), "{mine}");
        let mut catalogue = Catalogue::new();
        assert_eq!(catalogue.load_dir(&dir).len(), 1, "user.mine alone");
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn import_with_options_writes_metadata_and_enforces_licence_policy() {
        let dir = scratch("options");
        let source = dir.join("raw_lut.cube");
        std::fs::write(&source, table("Warm")).expect("a table");
        let looks = dir.join("looks");

        let nc = ImportOptions {
            name: Some("Blocked".to_owned()),
            licence: Some(Licence {
                spdx: "CC-BY-NC-4.0".to_owned(),
                author: "Someone".to_owned(),
                source: "https://example.com".to_owned(),
                evidence: "page".to_owned(),
                checked: "2026-12-07".to_owned(),
            }),
            ..Default::default()
        };
        let err = import_with_options(&looks, &source, &nc).expect_err("NC rejected");
        assert!(err.contains("non-commercial"), "{err}");
        assert!(!looks.join("user.blocked").exists());

        let good = ImportOptions {
            name: Some("Warm Cinema".to_owned()),
            space: Some(Space::Log),
            family: Some("film-stock".to_owned()),
            semantics: vec!["warm".to_owned(), "cinema".to_owned()],
            licence: Some(Licence {
                spdx: "CC0-1.0".to_owned(),
                author: "Author".to_owned(),
                source: "https://example.com/warm.cube".to_owned(),
                evidence: "LICENSE.txt".to_owned(),
                checked: "2026-12-07".to_owned(),
            }),
        };
        let id = import_with_options(&looks, &source, &good).expect("imports");
        assert_eq!(id, "user.warm-cinema");
        let pkg = Package::from_folder(&looks.join(&id)).expect("loads");
        assert_eq!(pkg.manifest.effect.family, "film-stock");
        assert_eq!(pkg.manifest.effect.semantics, vec!["warm", "cinema"]);
        assert_eq!(
            pkg.manifest.wgsl.as_ref().map(|w| w.space),
            Some(Space::Log)
        );
        assert_eq!(
            pkg.manifest.licence.as_ref().map(|l| l.spdx.as_str()),
            Some("CC0-1.0")
        );
        assert!(crate::licence::check_package(&pkg).is_ok());
        let _ = std::fs::remove_dir_all(&dir);
    }
}
