# Quran research databases

This directory is reserved for the nine SQLite research databases that were structurally audited. See [SOURCE-REGISTRY.md](./SOURCE-REGISTRY.md) for local schemas and counts, current QUL catalogue checksums, provenance gaps, licence conflicts and release gates.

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

**Do not bundle these local files in the app or Android APK yet.** Current QUL resource pages contain unresolved or conflicting licence information, and the local binaries have not been matched by checksum to the current published downloads. QUL's software repository licence does not automatically cover its datasets.

Before integration, verify each file's exact upstream version and checksum, confirm its applicable licence/corpus terms, and record the required attribution and permission for APK redistribution. The full evidence and checks are in [SOURCE-REGISTRY.md](./SOURCE-REGISTRY.md).

Keep original database content and filenames unchanged. QVP/Quran Engine remains authoritative for Quran text and rendering; these research databases must not synthesize or silently modify Quran text.
