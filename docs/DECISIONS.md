# Architecture Decisions

## ADR-0001 — Standalone Flutter repository
**Status:** Accepted

Create dawoodalbarakani/momken-quran as a new repository. Do not reuse or migrate the previous Expo repository in this phase.

## ADR-0002 — Six Flutter targets
**Status:** Accepted

Targets are Android, iOS, Web, Windows, macOS, and Linux. A package's platform declaration is not sufficient evidence; each platform must pass build and runtime checks.

## ADR-0003 — Hafs Madinah Mushaf
**Status:** Accepted

Use Hafs 'an Asim and the KFGQPC Madinah Mushaf page layout. Do not mix qira'at, page editions, data versions, or ornament versions.

## ADR-0004 — QVP as renderer, not content database
**Status:** Accepted

Use qvp_flutter for page rendering, layout, hit-testing, selection, and highlights. The app owns data-pack lifecycle and user state.

## ADR-0005 — SQLite for local user state
**Status:** Accepted

Use SQLite for bookmarks, reading position/history, preferences, and migrations. Platform adapters are:
- Android/iOS/macOS: sqflite.
- Windows/Linux: sqflite_common_ffi.
- Web: sqflite_common_ffi_web (experimental; must pass persistence and worker tests).

## ADR-0006 — Offline-first with verified data packs
**Status:** Accepted

Cache immutable QVP data locally, verify checksums, and retain the previous valid pack during updates. First-run reading requires bundled data or a successful initial download.

## ADR-0007 — Reader-only first release
**Status:** Accepted

Do not implement tafsir, translation, audio, memorization, topic analysis, knowledge graphs, or other study products in v1.

## ADR-0008 — Source and licensing provenance
**Status:** Accepted

Track source versions, checksums, notices, and rights for engine code, page data, artwork, ornaments, and fonts separately. Application source license remains undecided.
