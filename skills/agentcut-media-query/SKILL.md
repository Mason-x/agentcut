---
name: agentcut-media-query
description: Craft high-precision archival and stock media search queries and enforce commercial-use licensing rules before importing into agentcut.
---

# agentcut Media Query & Rights Skill

Use this skill when sourcing B-roll, archival photographs, historical footage, illustrations, or overlays for an `agentcut` edit.

## Query Crafting Rules

1. **Concrete visual nouns over abstract concepts**:
   - Bad: `"economic collapse anxiety"`, `"innovation future"`.
   - Good: `"1929 Wall Street crowd outside stock exchange"`, `"factory assembly line workers 1950s"`, `"aerial container ship port night"`.
2. **Match source type to era & subject**:
   - **Modern B-roll (post-2000)**: Stock video/photo APIs (Pexels, Pixabay, Unsplash) with orientation & minimum resolution filters (`>= 1280px` wide for 1080p edits).
   - **Historical / archival (pre-1970)**: Public-domain archives (Wikimedia Commons, Library of Congress, Internet Archive, Smithsonian Open Access, NASA, NARA, Europeana, Met Museum) using period-accurate terms and decade/year anchors.
   - **Diagrams / maps / botanical / scientific plates**: Open museum & scientific collections (Smithsonian, Biodiversity Heritage Library, Openverse CC0/PDM).
3. **Query expansion & fallback**:
   - Start with 3–5 specific keywords (`subject + setting + era/lighting`).
   - If results < 5, drop one constraint at a time (era -> setting -> secondary noun), never jump straight to generic single words.

## Commercial Licence Gate (Strict)

Before importing any external asset into `agentcut`:

- **Allow without restriction**: Public Domain (`PDM`, `CC0-1.0`, US Federal Government works, expired copyright verified in source metadata), `MIT`, `ISC`, `Apache-2.0`, stock commercial licences (Pexels, Pixabay, Unsplash).
- **Allow with mandatory attribution**: `CC-BY-4.0`, `CC-BY-3.0`, `CC-BY-2.0` -> record author, title, licence, and source URL in the project credits file.
- **Reject for commercial projects**: `NC` (NonCommercial), `ND` (NoDerivatives), `SA` (ShareAlike, incompatible with closed commercial video edits), `GPL`/`AGPL` assets, watermarked previews, or `unknown` / missing licence metadata.
- Record provenance (`source`, `url`, `author`, `spdx`, `checked`) alongside every imported file or overlay (`overlay_import` / `lut_import` enforces this automatically).
