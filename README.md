# Momken Quran

**مصحف ممكن** — an offline-first, Arabic-first Flutter reader for the Madinah Mushaf (Hafs 'an Asim), powered by qvp_flutter.

> **Current scope:** Reader only. Tafsir, translations, audio, memorization, topic exploration, and Quranic research engines are explicitly out of scope for the first release.

## Approved product decisions

- Flutter application for Android, iOS, Web, Windows, macOS, and Linux.
- Hafs 'an Asim narration; Madinah Mushaf (KFGQPC) page layout.
- qvp_flutter 0.8.x as the vector page-rendering engine.
- SQLite for local app state and indexes.
- Offline-first reading after the Mushaf data pack has been downloaded and verified.
- Independent repository; implementation follows Ponytail Full.

## Reader capabilities (initial release)

- Printed-page-faithful vector Mushaf rendering.
- Page, surah, juz, hizb, and rubʿ navigation where the QVP atlas provides the data.
- Word hit-testing and selection supported by QVP.
- Local bookmarks, last-read position, reading history, and reader preferences.
- Text search after the text index and normalization behavior are verified.
- Downloaded page data cached locally with version and checksum validation.
- Arabic RTL interface, accessible controls, light/dark themes, responsive layouts.

## Important data boundary

The qvp_flutter package contains the engine, **not** the 604 Mushaf page data. The app must obtain a pinned, versioned QVP data release (pages, word sidecars, atlas, and any compatible ornaments), verify its manifest/checksums, and cache it locally. Do not silently substitute a different narration, page edition, or data version.

Quran text and page artwork are sensitive content: every shipped data release must have recorded provenance, rights review, and verification against an authorised printed Mushaf. See [Data and content policy](docs/DATA_AND_CONTENT.md).

## Engineering documents

- [Architecture](docs/ARCHITECTURE.md)
- [Data and content policy](docs/DATA_AND_CONTENT.md)
- [Implementation roadmap](docs/ROADMAP.md)
- [Architecture decisions](docs/DECISIONS.md)
- [Phase 1 issue](https://github.com/dawoodalbarakani/momken-quran/issues/1)

## Development

Requires Flutter with Dart 3.12+.

First-time platform setup (generates the native/web platform folders and web SQLite runtime assets):

```bash
bash tool/bootstrap_platforms.sh
```

Then:

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --wasm
```

The web SQLite adapter is experimental upstream. Web persistence and worker behavior must pass the release gates documented in [Architecture](docs/ARCHITECTURE.md).

## Status

The repository and initial Flutter shell are being established. The QVP page-data integration and cross-platform engine verification are the first implementation gates; this README does not claim the reader is already complete.

## License

The application source license is **not yet selected**. Third-party engine, Mushaf data, artwork, fonts, and other assets retain their own licenses and notices. See [Data and content policy](docs/DATA_AND_CONTENT.md).
