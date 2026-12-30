# Momken Quran

**مصحف ممكن** — an Arabic-first Flutter Mushaf reader for the Madinah Mushaf (Hafs 'an Asim), powered by qvp_flutter.

## Approved product decisions
- Android, iOS, Web, Windows, macOS and Linux.
- Hafs 'an Asim; KFGQPC Madinah Mushaf page layout.
- qvp_flutter 0.8.0, pinned to the verified integration API.
- Immutable QVP page-data release v0.9.0.
- SQLite for local user state; offline-first durable data cache is a later phase.
- Independent repository; Ponytail Full implementation.

## Current implementation
- QVP Rust engine initialization (native FFI / WebAssembly).
- Vector Mushaf page rendering through QvpPageView.
- Verified loading of atlas, page data and word sidecars using SHA-256 from VERSION.json.
- Page 1 bootstrap and previous/next page navigation.
- Pinch zoom, pan, and word tap highlighting.
- Arabic RTL, responsive page stage, light/dark themes, loading and retry states.

## Data integrity
The engine package contains code, not the 604 page files. This app pins the separate data release and verifies each requested asset before decoding. The app checks the release version, page format, 604-page count, atlas count, decoded page number and availability of the Uthmani word form.

The v0.9.0 ornament bundle is deliberately not loaded with engine 0.8.0: upstream documents that ornament format as requiring engine 0.13.0+. Page files are independent of ornaments.

Current page assets are cached in memory only. Durable offline storage, full-pack download, atomic updates and recovery are planned for Phase 2. First use currently requires a network connection.

Quran text and artwork require provenance and review. The app must not generate or silently alter displayed Quran text. See [Data and content policy](docs/DATA_AND_CONTENT.md).

## Engineering documents
- [Architecture](docs/ARCHITECTURE.md)
- [Data and content policy](docs/DATA_AND_CONTENT.md)
- [Implementation roadmap](docs/ROADMAP.md)
- [Architecture decisions](docs/DECISIONS.md)
- [QVP integration task](https://github.com/dawoodalbarakani/momken-quran/issues/1)

## Development

Requires Flutter 3.22+ and Dart 3.6+.

```bash
bash tool/bootstrap_platforms.sh
flutter pub get
flutter analyze
flutter test
flutter build web
```

The web SQLite adapter is experimental upstream. Its persistence and worker behavior must pass release gates before the web build is considered production-ready.

## Status
The first real QVP reader integration is committed. CI and six-platform runtime verification remain in progress. The app is not yet a completed or store-ready Mushaf reader.

## License
The application source license is not yet selected. Third-party engine, Mushaf data, artwork, fonts and other assets retain their own licenses and notices.
