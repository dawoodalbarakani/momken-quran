# Quran database source and redistribution registry

This registry records the nine SQLite files audited for Momken Quran. It is deliberately conservative: a QUL resource page, the QUL software repository licence, and a locally supplied database file are not interchangeable proof that the exact local file may be redistributed.

## Audit baseline

All nine local SQLite files passed `PRAGMA integrity_check` with result `ok`. The schemas and row counts below describe the audited local files, not necessarily the latest QUL exports. No database content has been edited.

| Local file | Local schema | Rows | Current source candidate |
|---|---|---:|---|
| `ayah-lemma.db` | `lemmas(verse_key, text)` | 6,216 | [QUL Ayah Lemma](https://qul.tarteel.ai/resources/morphology/ayah-lemma) |
| `ayah-root.db` | `roots(verse_key, text)` | 6,214 | [QUL Ayah Root](https://qul.tarteel.ai/resources/morphology/ayah-root) |
| `ayah-stem.db` | `stems(verse_key, text)` | 6,236 | [QUL Ayah Stem](https://qul.tarteel.ai/resources/morphology/ayah-stem) |
| `ayah-matching.db` | `similar_ayahs(verse_key, matched_ayah_key, matched_words_count, coverage, score, match_words_range)` | 3,552 | [QUL Similar Ayah](https://qul.tarteel.ai/resources/similar-ayah/similar-ayah) |
| `ayah-themes.db` | `themes(theme, surah_number, ayah_from, ayah_to, keywords, total_ayahs)` | 2,098 | [QUL Ayah Theme](https://qul.tarteel.ai/resources/ayah-theme/ayah-theme) |
| `ayah-topics.db` | hierarchical `topics` table with topic IDs, names, parent IDs, descriptions, ayah lists and related topics | 2,512 | [QUL Ayah Topics](https://qul.tarteel.ai/resources/ayah-topics/topics) |
| `word-lemma.db` | `lemmas`, `lemma_words` | 4,817 lemmas; 72,510 mappings | [QUL Word Lemma](https://qul.tarteel.ai/resources/morphology/word-lemma) |
| `word-root.db` | `roots`, `root_words` | 1,642 roots; 50,298 mappings | [QUL Quran Word Roots](https://qul.tarteel.ai/resources/morphology/quran-word-roots) |
| `word-stem.db` | `stems`, `stem_words` | 12,113 stems; 77,427 mappings | [QUL Word Stem](https://qul.tarteel.ai/resources/morphology/word-stem) |

## Licensing decision

**None of the nine local files is currently cleared for bundling or redistribution in the Android APK.** This is a provenance/permission hold, not a finding that the resources are unusable.

| Resource family | What the current QUL catalogue says | Decision for the local file |
|---|---|---|
| Word lemma, word root, word stem | Catalogue pages show GNU GPL plus Corpus terms. | Hold until the applicable corpus terms, upstream attribution and exact local-file/version match are documented. |
| Ayah lemma, ayah root, ayah stem | Catalogue pages show “Licence not yet confirmed”. | Hold. |
| Ayah theme | Catalogue page shows “Licence not yet confirmed”; its licence detail states copyright information is unavailable. | Hold. |
| Similar Ayah | Catalogue page shows “Licence not yet confirmed”. | Hold. |
| Ayah topics | Current catalogue page shows CC BY 4.0. The local database uses a hierarchical schema that differs from the currently documented export shape. | Do not assume the local file is that exact CC BY 4.0 export. Confirm provenance/version and retain attribution before use. |

The MIT licence in the QUL GitHub repository applies to the QUL software repository; it does not automatically license every dataset distributed through QUL. QUL itself instructs users to check each resource's individual licence and to treat “Licence not yet confirmed” resources as not cleared for production use.

Useful QUL guidance:
- [QUL resource catalogue](https://qul.tarteel.ai/resources)
- [QUL FAQ](https://qul.tarteel.ai/docs/faq)
- [QUL software repository licence](https://github.com/TarteelAI/quranic-universal-library/blob/main/LICENSE)
- [QUL issue #731: resource licence clarification](https://github.com/TarteelAI/quranic-universal-library/issues/731)

## Data integrity and lookup checks

- Every local database passed SQLite integrity check.
- The three word-level mapping tables contain 72,510 lemma, 50,298 root and 77,427 stem mappings respectively. Each `word_location` is unique, well-formed as `surah:ayah:word_index`, and references an existing lexical record.
- The local topics database contains 2,512 records; 1,520 records have no Arabic topic name. The application must show an existing English name as fallback and must not invent Arabic translations.
- The local similar-ayah database contains four records whose `coverage` exceeds 100. Do not display these values as ordinary percentages or silently rewrite source records; investigate the source semantics/data first.
- QVP/Quran Engine remains authoritative for Quran text and rendering. These databases must never be used to synthesize, normalize, replace or silently correct Quranic text.

## Before production integration

For each file, record its exact upstream resource/version, download URL, local SHA-256, upstream checksum, licence evidence, attribution text and any additional corpus terms. Confirm that the local file matches the claimed upstream release. Keep the source files immutable; perform any application-specific indexing in a separate derived database only after licensing and transformation permissions are established.

Until those checks are complete, these files are audit inputs only and must not be added to Flutter assets or APK build steps.
