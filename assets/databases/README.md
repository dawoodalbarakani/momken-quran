# Quran research databases

This directory contains the nine SQLite research databases bundled with the Android application and accessed through the read-only `QuranResearchDatabase` repository. See [SOURCE-REGISTRY.md](./SOURCE-REGISTRY.md) for local schemas and counts, current QUL catalogue checksums, provenance gaps, licence conflicts and release gates.

Expected filenames:

- `ayah-lemma.db`
- `ayah-root.db`
- `ayah-stem.db`
- `ayah-matching.db`
- `ayah-themes.db`
- `ayah-topics.db`
- `word-lemma.db`
- `word-root.db`
- `word-stem.db`

## Integration status

All nine databases are included as Flutter assets and copied to the app's private support directory on demand. The application opens the copied databases read-only and refreshes a local copy when its bundled SHA-256 changes. Word-level lookup supplies lemma, root and stem metadata to the long-press word sheet; ayah-level lookup exposes lemma/root/stem strings, similar-ayah matches, themes and topic classifications.

The owner has explicitly directed that integration proceed now and that licensing review be handled later. This is an implementation decision, not a representation that dataset licensing has been resolved. The unresolved source, version and licence evidence remains documented in [SOURCE-REGISTRY.md](./SOURCE-REGISTRY.md).

Keep original database content and filenames unchanged. All nine databases are accessed offline; no runtime QUL API dependency is introduced. QVP/Quran Engine remains authoritative for Quran text and rendering; these research databases must not synthesize or silently modify Quran text.
