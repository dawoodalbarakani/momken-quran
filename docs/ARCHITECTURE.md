# Architecture

## Product boundary
Momken Quran is a reader for the Hafs KFGQPC Madinah Mushaf, edition 1441 AH. Quran.ws QVP is the renderer and interaction engine. Tafsir, audio, memorisation programmes, topic analysis, cloud accounts and social features require separately scoped data/services.

## Reader experience
- The Mushaf canvas occupies the full available reading area; reader chrome is initially hidden.
- A single tap reveals the top toolbar and bottom controls. Any subsequent pointer interaction resets a four-second inactivity timer; the controls fade out when the timer expires.
- Theme mode is persisted as System, Light or Dark using platform preferences.
- Search uses the bundled Hafs text provider on native platforms and returns the matching QVP page for navigation.
- The right-side index exposes Surah and Juz tabs. Surah start pages are resolved from the bundled Mushaf data; Juz navigation uses the Madinah Mushaf page index.
- The Today sheet reports the current reading position and date; it does not invent completion statistics or reading goals.
- Word, ayah and available exact-letter selections open contextual bottom sheets. Displayed Quran text continues to come from QVP or the bundled Hafs text provider; no text is generated or normalized.

## Runtime
- Flutter Arabic RTL interface.
- One QvpEngine owner per isolate.
- QvpPageView provides vector rendering, word hit testing, long-press range selection, pan and zoom.
- QvpAtlas supplies cross-page navigation metadata.
- QvpDataRepository verifies immutable data assets before decoding.
- QVL letter layers enable letter-level hit testing and tajweed styling.
- QTD scheme files provide printed tajweed colour rules; they contain no Quran text.
- SQLite owns bookmarks, reading position/history and preferences.

## QVP compatibility contract
- Pin `qvp_flutter 1.0.2`.
- Pin page data to `v1.1.0/hafs-kfgqpc-1441`.
- Require QVP page format 2 and 604 pages.
- Read `manifest.json` and verify the declared byte length and SHA-256 for every downloaded atlas, page and letter layer.
- Never mix page editions: each QVL layer and atlas belongs to its exact edition and page bytes.
- QVP 1.0 embeds word text, signs and search form in the page. Do not request legacy `NNN.words.json` files or call `attachWords`.
- Attach a page's QVL layer before applying QTD tajweed styles.
- Pin the Dar al-Maʿrifa scheme to `tajweed/v0.6.0/hafs-kfgqpc-1441`.
- Use `wordTextStandard` and `page.text` for labels/copy; do not expose font-encoded `word.text` as ordinary Unicode.
- Dispose pages, tajweed scheme, atlas and engine in dependency order.

## Platforms
| Platform | Engine |
|---|---|
| Android / iOS / macOS / Windows / Linux | QvpEngine.open() native FFI |
| Web | await QvpEngine.initWeb() with the matching package JS/WASM assets |

## Platform permissions and storage
The app requests only permissions needed for its first-run data download:
- **Android:** declare `android.permission.INTERNET` in the generated main manifest. The app stores the verified QVP pack under the application-support directory; it does not request broad external-storage access, media, camera, location or notification permissions.
- **iOS:** HTTPS networking and the app sandbox require no user-facing privacy permission prompt. The app-support directory is available inside the app container; no photo, location, microphone or tracking usage descriptions are added.
- **macOS:** enable `com.apple.security.network.client` in both Debug and Release entitlements so sandboxed builds can download the initial data pack. App-container storage needs no user-selected-files entitlement.
- **Windows Win32 and Linux desktop:** normal unpackaged desktop builds need no runtime permission prompt for HTTPS or app-private application-support storage. If later distributed as MSIX or Flatpak, the packaging manifest must explicitly grant its network capability; do not grant broad filesystem access for the QVP cache.
- **Web:** browser-managed HTTPS access; no native permissions.

`tool/configure_platform_permissions.py` applies Android and macOS settings after `flutter create`. Run it through `tool/bootstrap_platforms.sh` or the platform CI jobs whenever native scaffolding is regenerated.

## Android APK signing and upgrades
- CI restores one persistent Android debug keystore from the GitHub Actions repository secret `ANDROID_DEBUG_KEYSTORE_BASE64` to `$HOME/.android/debug.keystore` before building.
- Flutter's generated Android Gradle configuration uses the debug signing configuration for both Debug and Release unless a dedicated release signing configuration is added. Keeping this keystore stable therefore keeps both build types on the same signing certificate.
- The keystore must be generated once and retained securely. Never commit it or publish it as an artifact. The CI job intentionally fails instead of emitting an APK signed with a disposable runner key when the secret is missing.
- Create the persistent keystore once (keep the generated file private):
```bash
keytool -genkeypair -v -keystore debug.keystore -storepass android \
  -alias androiddebugkey -keypass android \
  -dname "CN=Android Debug,O=Android,C=US" -keyalg RSA -keysize 2048 -validity 10000
base64 -w 0 debug.keystore
```
Copy the Base64 output into the repository's Settings → Secrets and variables → Actions as `ANDROID_DEBUG_KEYSTORE_BASE64`. Do not commit the keystore, print the secret in CI logs, or rotate/replace it after distributing installable APKs.
- **Upgrade compatibility:** Android only permits in-place APK updates when the signing certificate and application ID match. Previously distributed CI APKs signed with an ephemeral runner key cannot be upgraded with the new persistent key; those installations require a one-time uninstall/reinstall unless the original signing keystore is recovered.

## Data lifecycle

### Native mobile and desktop
1. On first use, download `quran-engine-pages-hafs-kfgqpc-1441.tar.gz` from the canonical GitHub release `data-v1.1.0`; do not contact `cdn.quran.ws`.
2. Verify the fixed archive size (54,040,091 bytes) and SHA-256 before extraction.
3. Extract to a temporary staging directory. Validate `VERSION.json`, edition id, QVP format 2, page count and every declared file SHA-256.
4. Verify all 604 root-level `.qvp` pages and `atlas.qva`; activate the staged versioned directory only after all checks pass. Keep the previous complete pack until activation succeeds.
5. Load the atlas and requested page from the app-support directory. Verify each loaded asset against `VERSION.json` before decoding; no page CDN request is made.
6. Use `quran_text 0.1.0`'s bundled Hafs dataset for local text lookup and search.
7. Bundle the Dar al-Maʿrifa QTD scheme from the pinned `@quran.ws/tajweed-schemes` npm release at build time, verify its SHA-256 and embedded Mushaf id, and load it from Flutter assets.

### Web
1. Fetch the immutable Quran.ws CDN manifest and individual atlas/page assets over HTTPS.
2. Verify each asset's byte length and SHA-256 before decoding.
3. Do not download the opaque full-pack bundle: it is Brotli-compressed, and browsers do not expose a Brotli decoder for this archive format.

**First-run requirement:** native installs need an internet connection and at least 54,040,091 bytes of temporary download space plus extracted storage. After the verified pack is installed, the page renderer and text search work from local data. The published page archive does not contain a complete 604-file QVL set; letter-level hit testing and tajweed coloring are available only where a matching verified QVL layer exists.

## SQLite user-state schema
- bookmarks: id, surah_number, ayah_number, page_number, label, created_at.
- reading_position: page_number, surah_number, ayah_number, updated_at.
- reading_history: id, page_number, surah_number, ayah_number, opened_at.
- reader_preferences: key, value, updated_at.
- schema_migrations: version, applied_at.

## Quality gates
- All six platforms build and load QVP.
- Page 1 visually matches an authorised printed Mushaf.
- QVP manifest/page checksums, optional QVL checksums, and the edition-specific QTD manifest checksum are verified before decoding/attachment.
- Word, ayah, selection and tajweed interactions are tested on real runtime.
- Offline restart and IndexedDB persistence are required before offline-first release.
- Quran display text is never generated or silently normalized.
