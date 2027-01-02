# QVP Capability Audit

**Audited package:** `qvp_flutter 1.0.2` (the version pinned in `pubspec.yaml`).  
**Audited engine source:** `quran-ws/quran-engine`, release `v1.0.2`.  
**Quran data pinned by the app:** `v1.1.0`, mushaf `hafs-kfgqpc-1441`, 604 pages, page format 2.  
**Scope:** Flutter reader integration. This document distinguishes engine capabilities from features the app already integrates; it does not claim that every optional data file is bundled.

## 1. Current integration

| Capability | QVP API / data | Momken Quran status |
|---|---|---|
| Vector page rendering | `QvpEngine.loadPage`, `QvpPageView` | Integrated; QVP remains the only mushaf page renderer. |
| Cross-page navigation metadata | `QvpAtlas`: `pageOf`, `pageRange`, `surah`, `juz`, `hizb`, `rubuAlHizb`, `searchSurahs` | Atlas is loaded and used for reader metadata/navigation. |
| Letter geometry | Matching `NNN.qvl`; `attachLetters`, `letters`, `letterMembers`, `letterAtOffset` | Native pinned archive contains all 604 matching QVL layers; each page attaches its own verified layer before letter-aware features are used. Web remains conditional on its CDN manifest. |
| Word hit-testing | `hitTestView`, `hitTestExactView`, `hitTest` | Used by the custom long-press path with the persisted hitMaxDistance passed through QvpHitOptions; short tap remains reserved for reader controls. |
| Letter hit-testing | `hitTestLetterView`, `hitTestLetter` | Integrated into long press: only exact hits with a valid letter index in the same word as the primary word hit are accepted; otherwise the app falls back to the word sheet. The selected glyph receives a letter-only style. |
| Word-level highlighting | `highlight(T.word(index), style)` | Used for the selected word. |
| Ayah highlighting | `highlight(T.ayah(surah, ayah), style)` | Used for ayah details. |
| Tajweed | `QvpEngine.loadTajweed`, `styleTajweed`, `tajweedClassAt` | Dar al-Maarifa scheme is loaded and page colouring is applied after matching QVL attaches. Exact letter long press resolves the rule using the letter's code-point offset and displays the scheme-provided Arabic class label when available. |
| Memorisation masks | `mask`, `maskFrom`, `maskOptions`, `unmaskNext`, `maskBack`, `removeMask` | Page/selected-ayah mask controls are integrated. |
| Progressive reveal | `revealStart`, `revealGoto`, `revealStepOf`, `revealStop` | Integrated in the memorisation sheet. |
| Page layout and page palette | `QvpViewLayout`, `QvpLayoutSpec`, `QvpPageView.paper/defaultInk` | Persistent settings drive layout and a shared page appearance selector (auto/light/dark/paper) drives QVP paper and ink immediately; header/footer reservations and page grid remain app-controlled. QVO dress palette integration is a separate pending step. |
| Zoom and pan | `QvpViewController`, `QvpZoomMode`, `maxZoom`, `panZoomEnabled` | Integrated with persisted stepped/continuous/magnify mode, pan/zoom toggle and max zoom setting. maxZoom is the magnifier ceiling in QVP 1.0.2, not a universal zoom multiplier. |
| Page text and search | `text`, `wordTextStandard`, `search` | Global search uses the local Quran text repository; the search screen also offers QVP-native search on the currently loaded page and opens the matched word details. |
| Recitation alignment | `ayahWordCount`, `reciteMap` | API available; no verified audio segment timing integration yet. |
| Passage composition | `QvpPassage.load`, `layout`, `paintPassage` | Integrated as the sole ayah visual preview in word and ayah details; duplicate plain-text ayah previews were removed. The full-page reader remains QVP. |
| Ornaments / page dressing | `QvpEngine.loadOrnaments`, `QvpPage.dress`, `undress`, `QvpPassage.dress` | The full-page reader intentionally leaves `QvpPage.dress` disabled so the decorative outer frame is not drawn around the Quran page. The verified QVO set remains available for ayah passage previews, whose ornament palette follows page appearance. |
| Vector crop / export | `QvpPage.cropBounds`, `cropSvg` (Flutter 1.0.2) | `cropSvg(T.word(...))` supplies the selected-word vector preview. Ayah previews spanning pages continue to use `QvpPassage`; export UI is not integrated. |

## 2. Confirmed API capabilities

### Page and atlas
- Load a page and query its words, ayahs, decorations, divisions and layout.
- Resolve a page for an ayah, find a page's ayah range, query surahs and division starts.
- Search surah names through the atlas. This is not a full Quran-text search index.

### Word and letter interaction
- Hit-test a point in viewport coordinates with `hitTestView`; `QvpPageView` also exposes `onWordTap`, `onDecorationTap` and `onEmptyTap` callbacks.
- The current app intentionally uses its own pointer listener for the required short-tap / long-press contract instead of enabling QVP's built-in drag selection. The app passes QvpHitOptions(maxDistance: hitMaxDistance) to both word and letter long-press hit tests; QVP defines maxDistance <= 0 as unlimited.
- Hit-test a letter/mark with `hitTestLetterView`; inspect `word`, `letter`, `at`, `mark`, `markName`, `isExact` and distance.
- Read a word's letters and their vector members, and map text offsets to letter indices.
- Apply letter-level styles with `QvpLetterQuery` and `styleLetters`.
- The native pinned archive is required to declare all 604 QVL files and the matching QVO set in VERSION.json. A page is treated as letter-enabled only after its own QVL has attached successfully. Web support remains manifest-gated.

### Highlights, masks and memorisation
- Highlight a word, ayah, range or other supported target using `QvpHighlightStyle`.
- Select one or more words and read selection text/citation.
- Mask targets using `hide`, `block` or `blur`; configure block colour, padding, radius and transitions.
- Reveal words or ayahs progressively and move the reveal window to a step.

### Tajweed
- A loaded `QvpTajweed` exposes its header, classes, legend, class count and class colours.
- `styleTajweed` can colour all classes or one `classIndex`; `tajweedClassAt` identifies the rule class for a character offset.
- Tajweed styling requires the page's matching letter layer.

### Layout and zoom
- Layout accepts viewport dimensions, top/bottom/left/right padding, line spacing, fill-height, grid lines, crop margins, aspect slack, reflow, banner zoom and surah-header frames.
- The Flutter view wrapper exposes page paper/ink colours, hit distance, selection enablement, pan/zoom enablement, selection band and maximum zoom. Momken disables the paper shadow to remove the framed-sheet appearance.
- Momken persists the Flutter-exposed reader controls locally. It deliberately keeps selection disabled to preserve short-tap controls and long-press word details.
- `cropLeft`, `cropRight`, `bannerZoom` and `reflow` exist on the lower-level `QvpLayoutSpec`, but are not exposed by `QvpViewLayout` in Flutter 1.0.2; the app does not show inert controls for them.
- Zoom modes are stepped, continuous and magnify. Do not enable a new mode without validating page legibility and the existing page 1–2 layout requirements.

### Passages and ornaments
- `QvpPassage` can compose a contiguous ayah range (or basmalah / ayah marker) from loaded pages into a separate responsive passage layout.
- `QvpOrnaments` can load ornament sets and expose styles, kinds and licence metadata. `dress` replaces the page's current dress; `undress` restores its printed rings/bands.
- The native pinned archive includes the QVL and QVO assets; every extracted file is checked against VERSION.json, the archive against its pinned SHA-256, the QVO style against the selected mushaf, and every selected ornament against its embedded licence. The tajweed scheme remains independently versioned and verified.

## 3. Integration priorities

1. **Keep the current word long-press contract.** Short tap continues to toggle reader controls; long press selects one word, highlights that word only, and opens the existing bottom sheet. Movement cancels the long-press timer. Do not turn on QVP's drag-selection gesture as a side effect.
2. **Preserve exact letter-aware long press.** Use `hitTestLetterView` only after confirming the matching page's letter layer is attached. Require an exact hit, a valid letter index, and a matching word index; otherwise keep the word details fallback. Read the character offset from the QVL letter record, not from the word hit. Apply a letter-only style and resolve the Tajweed class with `tajweedClassAt` when the scheme and offset are available.
3. **Expose the Tajweed legend and per-letter rule.** Use the loaded scheme's own legend and `tajweedClassAt`; do not hardcode a separate rule-to-colour map.
4. **Improve memorisation UX using existing QVP operations.** Offer word/ayah/page scopes and hide/block/blur styles, preserving current reveal state and page lifecycle.
5. **Validate passage previews and QVO dressing on physical Android.** The QVP passage preview retains its licensed QVO ayah medallion; verify painting, cross-page clipping, opening-page frames, layout and disposal on-device. The full-page reader intentionally has no added QVO outer frame.
6. **Keep QVO ornaments scoped to passage previews.** The pinned native release contains the verified Hafs 1441 ornament style; retain its attribution and validate passage ornament placement without dressing the full Quran page.
7. **Improve recitation mapping and export.** QVP page-local search is integrated as an optional scope alongside the existing full-text local search; it uses the engine's Arabic normalization and returns word-indexed matches. `reciteMap` maps segment counts to words but does not provide audio timing. `cropBounds` and `cropSvg` are available in Flutter 1.0.2: `cropSvg(T.word(...))` can render a word-only SVG crop; `cropSvg(T.ayah(...))` on one page may omit words when an ayah crosses page boundaries, so use `QvpPassage` for the complete ayah preview. Export UI remains unintegrated.

## 4. Guardrails

- Do not change Quran text, page glyphs or the pinned page-data version as part of a UI integration.
- Do not claim letter-level hit-testing works on a page until `hasLetters()` is true and the hit is validated.
- Do not treat `reciteMap` as an audio source or timing provider.
- Do not use ornament files without checking their embedded/source licence.
- Keep web deployment paused; CI web compilation is validation only. Android APK remains the delivery target.

## 5. Upstream version note

The upstream engine has a `v1.0.2` release after the app's pinned `1.0.1`. Its release note describes a medallion placement fix for the `hafs-kfgqpc-1405` mushaf and states that no page of `hafs-kfgqpc-1441` changes. The app now pins `qvp_flutter 1.0.2`; its package upgrade was validated by the Android CI run recorded in the repository.


## 6. App settings wiring (verified against QVP Flutter 1.0.2)

| Setting | App control | Runtime consumer | Notes |
|---|---|---|---|
| Line spacing | Slider | QvpViewLayout.lineSpacing | Persisted locally. |
| Side padding | Slider | QvpViewLayout.padSide | Does not alter reserved header/footer/control bands. |
| Aspect slack | Slider | QvpViewLayout.maxAspectSlack | Persisted locally. |
| Fill available height | Switch | QvpViewLayout.fillHeight | App guard keeps pages 1–2 on their printed layout. |
| Surah header frames | Switch | QvpViewLayout.surahHeaderFrames | Uses frames present in the page data. |
| Pan/zoom | Switch | QvpPageView.panZoomEnabled | Does not enable QVP text-selection gestures. |
| Maximum zoom | Slider | QvpPageView.maxZoom | QVP documents this as the magnifier ceiling. |
| Hit distance | Slider | QvpPageView.hitMaxDistance and custom long-press QvpHitOptions.maxDistance | QVP defines zero or below as unlimited. |
| Paper shadow | Switch | QvpPageView.paperShadow | Presentation only. |
| Zoom mode | Selector | QvpPageViewState.setZoomMode | Stepped, continuous or magnify. |
| Tajweed | Switch | QvpPage.styleTajweed / removeStyle | Requires matching letter geometry on the loaded page. |

The settings model is persisted through SharedPreferences; serialization, range clamping and invalid zoom-mode fallback are covered by unit tests. No UI control is provided for lower-level fields that the Flutter view wrapper does not expose (for example crop margins or banner zoom). Header/footer padding, page grid lines, printed pages 1–2 and selection-disabled interaction remain protected app invariants.


## 7. Unified page appearance

The app's persisted `QvpReaderSettings.pageAppearance` controls the QVP page palette: `auto`, `light`, `dark` or `paper`. Manual dark/light/paper selection synchronizes the app Material theme to the matching brightness; changing the app theme resets page appearance to `auto`. The reader passes the same resolved paper and ink to `QvpPageView` and QVP passage previews, and uses the resolved darkness for QVO dressing.
