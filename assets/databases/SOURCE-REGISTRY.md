# Quran database source and redistribution registry

This registry records the nine SQLite files previously audited for Momken Quran. It distinguishes the locally supplied files from current QUL catalogue resources. A matching resource name or schema is not proof that a local binary is the current upstream download.

## Local audit baseline

All nine local SQLite files passed `PRAGMA integrity_check` with result `ok`. The local sizes and schemas below were recorded during the prior binary audit. No database content has been edited.

| Local file | Local size (bytes) | Local schema / row counts | QUL source candidate |
|---|---:|---|---|
| `ayah-lemma.db` | 1,024,000 | `lemmas(verse_key, text)`; 6,216 rows | [Ayah Lemma](https://qul.tarteel.ai/resources/morphology/ayah-lemma) |
| `ayah-root.db` | 442,368 | `roots(verse_key, text)`; 6,214 rows | [Ayah Root](https://qul.tarteel.ai/resources/morphology/ayah-root) |
| `ayah-stem.db` | 1,200,128 | `stems(verse_key, text)`; 6,236 rows | [Ayah Stem](https://qul.tarteel.ai/resources/morphology/ayah-stem) |
| `ayah-matching.db` | 126,976 | `similar_ayahs(verse_key, matched_ayah_key, matched_words_count, coverage, score, match_words_range)`; 3,552 rows | [Similar Ayah](https://qul.tarteel.ai/resources/similar-ayah/similar-ayah) |
| `ayah-themes.db` | 241,664 | `themes(theme, surah_number, ayah_from, ayah_to, keywords, total_ayahs)`; 2,098 rows | [Ayah Theme](https://qul.tarteel.ai/resources/ayah-theme/ayah-theme) |
| `ayah-topics.db` | 438,272 | hierarchical `topics` table; 2,512 rows | [Topics](https://qul.tarteel.ai/resources/ayah-topics/topics) |
| `word-lemma.db` | 1,486,848 | `lemmas` 4,817 rows; `lemma_words` 72,510 rows | [Word Lemma](https://qul.tarteel.ai/resources/morphology/word-lemma) |
| `word-root.db` | 954,368 | `roots` 1,642 rows; `root_words` 50,298 rows | [Word Root](https://qul.tarteel.ai/resources/morphology/quran-word-roots) |
| `word-stem.db` | 1,859,584 | `stems` 12,113 rows; `stem_words` 77,427 rows | [Word Stem](https://qul.tarteel.ai/resources/morphology/word-stem) |

## Current catalogue evidence and file matching

QUL documents a public catalogue JSON/manifest with per-file MD5, byte size, update time, download URL, schema and licence. Its API documentation says consumers should verify downloaded files against the catalogue MD5. The catalogue JSON endpoints returned HTTP 403 from the authorized Development host. Local MD5 and SHA-256 values were computed on 2027-01-02 and are recorded in the checksum section below; comparison is therefore limited to published resource-page MD5 values.

Published catalogue metadata visible on the resource pages includes:

| QUL resource | Published SQLite size / MD5 | Local comparison |
|---|---|---|
| Ayah Lemma | 261.5 KB; MD5 `21fa2dd42a72f86d69de9d665fbc22e2` | Local file is 1,024,000 bytes; not established as this release. |
| Ayah Root | 151.3 KB; MD5 `406ccfcf23b799a1b1e22747551d8cdd` | Local file is 442,368 bytes; not established as this release. |
| Ayah Stem | 311.1 KB; MD5 `0a0dbc0eeded59b039d57371542bb7b0` | Local file is 1,200,128 bytes; not established as this release. |
| Word Lemma | 718.8 KB; MD5 `28272b6d22288360e61a85c0eae28362` | Local file is 1,486,848 bytes; not established as this release. |
| Word Root | 461.9 KB; MD5 `bb0c252b20ccdda0cec94d7d440560d3` | Local file is 954,368 bytes; not established as this release. |
| Word Stem | 937.9 KB; MD5 `d34cf66b45428e1e71cca30ff834a21e` | Local file is 1,859,584 bytes; not established as this release. |
| Ayah Topics | 142.1 KB; MD5 `ca782ce127b5e3d35d8096a67fd7fdc4` | Local file is 438,272 bytes and has a different schema shape; not established as this release. |
| Ayah Theme | 93.9 KB; MD5 `e35ceb1e6e81d919791d3b3c6fae2cba` | Local file is 241,664 bytes; not established as this release. |
| Similar Ayah | Current page lists JSON MD5 `622c52a965b206ec77bd7df10851d510`; the page also offers SQLite. | The published MD5 shown is for JSON, not a confirmed checksum for the local SQLite file. |

The significant size differences are evidence that the local files are not demonstrated to be byte-identical to the currently advertised downloads. They may be older exports or transformed files; provenance remains unverified. Do not replace or modify them on this assumption.

## Licensing status — unresolved; integration authorized by owner

QUL states that every resource has its own licence and that resources marked “Licence not yet confirmed” are not cleared for production use. The QUL software repository's MIT licence covers the software, not automatically the datasets.

The resource pages and their tab-specific views have returned inconsistent licence labels during this review. The owner explicitly instructed that the nine databases be integrated into the Android APK now and that licensing be resolved later. Accordingly, the app bundles them under that product decision; this does not resolve or certify the legal licence position. Keep the issue visible for a later licensing review.

| Resource family | Evidence seen | Current decision |
|---|---|---|
| Ayah Lemma / Root / Stem | Resource pages show “Licence not yet confirmed”. | Bundled by owner direction; licensing follow-up pending. |
| Word Lemma | Main resource listing shows “Licence not yet confirmed”; some morphology docs/tab views have shown “GNU GPL + Corpus terms”. | Bundled by owner direction; conflicting licence evidence remains open. |
| Word Root | Main page has not consistently exposed a licence; docs view shows “GNU GPL + Corpus terms”, while licence view says copyright information is unavailable. | Bundled by owner direction; conflicting licence evidence remains open. |
| Word Stem | Main page shows “Licence not yet confirmed”; docs view has shown “GNU GPL + Corpus terms”. | Bundled by owner direction; conflicting licence evidence remains open. |
| Ayah Theme | Licence page says QUL does not have copyright information for the resource. | Bundled by owner direction; licensing follow-up pending. |
| Similar Ayah | Resource page shows “Licence not yet confirmed”. | Bundled by owner direction; licensing follow-up pending. |
| Ayah Topics | Docs tab has shown CC BY 4.0, while the main resource page and licence view have shown “Licence not yet confirmed” / no copyright information. | Bundled by owner direction; conflicting licence evidence remains open. |

Relevant QUL references:
- [Resource catalogue](https://qul.tarteel.ai/resources)
- [QUL FAQ — per-resource licensing and production-use rule](https://qul.tarteel.ai/docs/faq)
- [QUL API docs — catalogue JSON, resource metadata, MD5 and manifest](https://qul.tarteel.ai/docs/api)
- [QUL software repository LICENSE](https://github.com/TarteelAI/quranic-universal-library/blob/main/LICENSE)
- [QUL licence clarification issue #731](https://github.com/TarteelAI/quranic-universal-library/issues/731)

## Data integrity and lookup checks

- Every local database passed SQLite integrity check.
- Word-level mapping counts: 72,510 lemma mappings, 50,298 root mappings and 77,427 stem mappings. Each `word_location` was unique, well-formed as `surah:ayah:word_index`, and referenced an existing lexical record.
- The local topics database has 1,520 rows without an Arabic topic name. The app must show an existing English name as fallback; do not invent Arabic translations.
- The local similar-ayah database has four records with `coverage > 100`. Do not show these as ordinary percentages or silently rewrite source data; investigate the source semantics first.
- QVP/Quran Engine remains authoritative for Quran text and rendering. Never synthesize, normalize, replace or silently correct Quranic text using these research datasets.

## Follow-up gates for the deferred licensing review

For every local file:
1. Obtain the exact upstream resource release and download URL.
2. Compute local MD5 and SHA-256, then compare the MD5 to the QUL catalogue's current file record (or obtain written confirmation for an older release).
3. Record the exact licence text, copyright holder, corpus terms and required attribution.
4. Confirm redistribution in a public Android APK and commercial use are permitted.
5. Preserve the original binary unchanged. If transformation is allowed, keep derived indexes separate and document the transformation.

The owner has authorized APK bundling before these follow-up gates are complete. Do not interpret that authorization as evidence that the rights have been confirmed. Revisit the exact release provenance, licence, attribution and commercial redistribution terms in a dedicated follow-up.


## Local binary checksums — 2027-01-02

The previously audited files were still present on the authorized Development host. Their local checksums were computed directly from those nine files. The QUL catalogue JSON endpoints returned HTTP 403 from that host during this run, so the comparison is limited to the published resource-page MD5 values above.

| Local file | Local MD5 | Local SHA-256 |
|---|---|---|
| `ayah-lemma.db` | `8712d842bbf168e129f19a54a19a0326` | `1e15b55442c773ad2ff7310e5f8f5f73b7afdc3c4dd6b1f9425dfd4f2e5561e7` |
| `ayah-matching.db` | `259a25a1ab24bde0ae3c8801ca1f1fab` | `e537a43240d29b625bb4e8b6fdd0e79e200af27db06e966f3f2fd5580bb9b3c6` |
| `ayah-root.db` | `18c50aea3754de15642a2389db1cd4b1` | `2dc5b47e942fc68577b90da102be115dfdd3b7ae79b090879a0ff392ec163e50` |
| `ayah-stem.db` | `d8484202ed645e2d9866636c963ec909` | `4473d1d061acd9d7e2e1dfa1288af638ad9fa93a5b54d85496cb5466c3542` |
| `ayah-themes.db` | `67ff1699abdef7618fc52782c1c711d1` | `b3c20c4fab472586904543ed12c87e2ac616ce629ac18a125357408e50927a42` |
| `ayah-topics.db` | `91cfb291f09fc91f6932b0761cfd793b` | `1190772e8735965a8035b3f886c2f44cab04a204352f16edce59b7a5acf760ad` |
| `word-lemma.db` | `eb18d11427b90e3bbba3b6b04c898867` | `9a210ac2e724f0009d2b04e8e2f79b66b232689af608c4e1b2c8dceb655d4ccc` |
| `word-root.db` | `6a1654078c47566c581d273fe51017f8` | `d2091e8bf69426be0cfae5caff70ed08ca4af691a41d70e7782395372a5b01b5` |
| `word-stem.db` | `b32d62a7d0664be638cd54dd56af9a82` | `90e9fb8ef0d08c5f53220df9c585deb001743797fd46475fb6279d80dd6ccc90` |

None of the eight local MD5 values for resources with a published SQLite MD5 matches the published value shown above. For Similar Ayah, the currently visible published checksum is for JSON and is not comparable to the local SQLite file. This confirms that the local binaries are not byte-identical to the currently advertised SQLite releases for those eight resources; it does not identify their original release or provenance.

**Decision unchanged:** all nine files remain excluded from APK redistribution pending exact provenance and licence clearance. The checksums are fingerprints only; they do not establish copyright ownership or permission.


## Application integration — 2027-01-02

All nine existing SQLite binaries are now declared as explicit Flutter assets in `pubspec.yaml`. `QuranResearchDatabase` copies each database to the app-private support directory on demand, checks the bundled SHA-256 to refresh stale local copies, and opens the files read-only.

Connected application capabilities:
- Word long-press lookup: lemma, triliteral root and stem from the three word databases.
- Ayah morphology: lemma/root/stem text from the three ayah databases.
- Similar-ayah matches, ayah themes and topic classifications from the remaining three databases.
- Topic labels use the Arabic name when present and the existing English name as fallback; no Arabic translations are invented.
- Similar-ayah coverage values above 100 are not presented as percentages.
- QVP/Quran Engine remains authoritative for Quran text and rendering. Research data is supplementary only.

The database repository is lazy-loaded and does not introduce a runtime network dependency on QUL.
