# Quran research databases

This directory is reserved for the nine SQLite research databases that were structurally audited. See [SOURCE-REGISTRY.md](./SOURCE-REGISTRY.md) for schemas, row counts, provenance candidates, data-quality findings and per-resource licensing status.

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

## Redistribution status

The local files are **not yet cleared for inclusion in the app or APK**. QUL assigns licences per resource; the QUL software repository's MIT licence does not automatically cover its datasets. Some catalogue resources are marked “Licence not yet confirmed”, and the local files' exact versions/checksums have not yet been matched to current catalogue exports.

Do not add these databases to Flutter's bundled assets, release archives or APK until the relevant licence, corpus terms, attribution and exact file provenance have been verified and recorded in [SOURCE-REGISTRY.md](./SOURCE-REGISTRY.md).

Keep original database content and filenames unchanged. Quran text and rendering remain the responsibility of the pinned QVP/Quran Engine; these research databases must not be used to synthesize or silently modify Quran text.
