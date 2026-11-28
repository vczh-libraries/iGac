# Test Matrix Card 2026-11-28T18:09:04.641Z

## Test Matrix

macOS 26.5.2 arm64; current platform Core over MiniHTTP; Playwright WebKit 26.0. Chromium supplements permitted clipboard and native CDP touch/composition checks. These are native-Core browser-renderer results, not Wasm results. Timestamps are UTC attempt starts.

| Test Item | 1st |
| --- | --- |
| Build / resource generation / import / sync | 2026-11-28T18:09:04.641Z |
| [macOS][`/RPT`][`/MiniHttp`] | 2026-11-28T19:25:45.500Z |
| [macOS][`/FCT`][`/MiniHttp`] | 2026-11-28T19:50:07.448Z |
| [macOS][`/RVMT`][`/MiniHttp`][Native `RemotingTest_RvmHost` over network] | 2026-11-28T19:26:14.033Z |
| [macOS][`/RVMT`][`/MiniHttp`][Native `RemotingTest_RvmHost` over stdio `/Cli:<command>`] | 2026-11-28T19:26:27.601Z |
| [macOS][`/RVMT`][`/MiniHttp`][GacJS browser host `?rvmhost`] | 2026-11-28T19:26:36.251Z |
| [macOS][`/RVMT`][`/MiniHttp`][GacJS Node `cli.js` over network] | 2026-11-28T19:26:50.746Z |
| [macOS][`/RVMT`][`/MiniHttp`][GacJS Node `cli.js` over stdio `/Cli:<command>`] | 2026-11-28T19:27:04.484Z |

## Preparation and lifecycle evidence

- GacJS import → codegen → build → test completed at 2026-11-28T18:13:42.370Z: 282 tests across 11 packages passed. The Windows-only protocol E2E phase reported its expected macOS skip. The platform's final import → syncProj → build returned 0 for every step after both source fixes, finishing at 2026-11-28T21:22:06.970Z; evidence: `<iGac repo>/build/rpXPlat-20261128/workarea-final-build.json`.
- RPT passed initial UI, local shortcut dialogs, complete mouse/modifier payloads, exact three grid rows/Clear, modal dismissal, renderer closure/replacement, concurrent takeover, detached-input rejection, normal exit and fatal handling. Evidence: `<iGac repo>/build/rpXPlat-20261128/browser/lifecycle-2026-11-28T19-25-45.500Z/summary.json`.
- Each of the five RVM host modes passed Unicode RPC, second-host rejection, replacement/takeover/detached input, normal exit, idle host loss and an actually blocked RPC. Network blocked cases retained positive socket queues, browser-host routes were held, and stdio hosts were suspended with an outstanding requester operation. The browser host page stayed alive while renderers were replaced. Stdio command quoting included a host filename containing spaces.
- Fatal runs asserted the exact single outbound Core error packet, one browser error, nonzero Core termination, visible error mask, hidden success mask and no reconnect. WebKit's uncaught exception string adds `Error: `; wire payload and mask retain the exact unprefixed message.

| RVM host | Evidence |
| --- | --- |
| Native network | `<iGac repo>/build/rpXPlat-20261128/browser/lifecycle-2026-11-28T19-26-14.033Z/summary.json` |
| Native stdio | `<iGac repo>/build/rpXPlat-20261128/browser/lifecycle-2026-11-28T19-26-27.601Z/summary.json` |
| Browser | `<iGac repo>/build/rpXPlat-20261128/browser/lifecycle-2026-11-28T19-26-36.251Z/summary.json` |
| Node network | `<iGac repo>/build/rpXPlat-20261128/browser/lifecycle-2026-11-28T19-26-50.746Z/summary.json` |
| Node stdio | `<iGac repo>/build/rpXPlat-20261128/browser/lifecycle-2026-11-28T19-27-04.484Z/summary.json` |

## FCT evidence

- Both document editors passed applicable clipboard, formatting, color/font dialogs, image insertion/delete/undo, hyperlinks, exact context menus and command states, private/RTF/HTML persistence with decoded image pixels, and edit modes. Ribbon passed all eight named styles at wide/narrow widths; Toolstrip used point selection and visible menu commands. Evidence: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T19-50-07.448Z/`; Toolstrip point clipboard retry: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-03-51.633Z/`.
- Vertical layout/palette and Raw Clock passed in both editor variants: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-01-52.461Z/` and `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-02-32.996Z/`. The responsive modal passed all four appearances, all 24 film/director rows, eight accounts, selection-arrow pixels, 96/32 image dimensions, scrolling, three close paths and palette changes: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-04-29.732Z/`.
- The completion suite passed both list sequences/Clear, two independent retained editor markers, closed/concurrent replacement, detached-input rejection, local shortcuts and complete mouse payload checks before/after replacement, ordinary/rapid capture with release outside the renderer surface, normal Close and visible Force Exit: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-16-10.416Z/`.
- All four touch groups passed both WebKit DOM injection and Chromium native CDP touch at 1200×900: `<iGac repo>/build/rpXPlat-20261128/browser/browser-touch-webkit-result.json` and `<iGac repo>/build/rpXPlat-20261128/browser/browser-touch-chromium-result.json`. Chromium passed all eight editing cases; WebKit passed the four cases that do not require CDP. This establishes automated event/composition handling, not physical IME or touch hardware.
- Ribbon sample groups, read-only rejection and palette retention passed the final supplement: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T21-13-07.706Z/`. Toolstrip point-selection palette retention also passed: `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T21-14-45.987Z/`.

### Browser clipboard routing

| Core routing / editor | Result | Evidence |
| --- | --- | --- |
| Renderer OS / Ribbon | pass | `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-19-57.253Z/` |
| Renderer OS / Toolstrip point | pass | `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-23-43.259Z/` |
| Core fake, denied sharing / Ribbon | pass | `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-20-48.377Z/` |
| Core fake, denied sharing / Toolstrip point | pass | `<iGac repo>/build/rpXPlat-20261128/browser/document-2026-11-28T20-20-48.377Z/` |

Fresh rows checked external content seeded before connection, Paste enablement, exact Unicode and selected-range Cut/Paste, independent renderer-side Clipboard API reads, complete styled fixture with images and fake-clipboard isolation. OS rows also checked unsupported-only content and standalone bitmap private reload. Helper comparisons decode XML sp/tab/br nodes and wait for the acknowledged caret before pasting.

## Issues Found and Fix

No browser-specific source defect was established. Initial lifecycle attempts used stale driver state, closed the view-model host with its renderer, or sent non-ASCII keydown/keyup without text insertion. Fresh serialized runs with proper text input passed. Initial FCT failures used hidden compact Ribbon controls, stale popup bounds, default-face XML assumptions or insufficient point-caret acknowledgement. Corrected suites above supersede those helper failures; none is marked `(fixed)`.

The shared single-line range fix found in TUI/GUI grid testing is documented in `<iGac repo>/TestMatrix_Tui.md`; the current platform Core includes it. Generated snapshot-index output exactly matched the fetched upstream generated commit and was not duplicated.

Final synchronization included upstream GacJS `adc710cb` (Wasm-only clipboard test guard and documentation) and GacUI `d3524557e` (Linux Wasm test card). Neither changes the native-Core/browser runtime exercised here. This macOS run does not claim the separate upstream Wasm verification.

## Limitations and exclusions

| Check | Result | Reason |
| --- | --- | --- |
| Physical IME/candidate interaction, touch hardware and global shortcuts | | Locked desktop; automated browser input is reported separately. |
| WebKit permitted external Clipboard API reads | | Permission unavailable in this environment; Chromium supplied that coverage. |
| WebKit CDP-only IME/editing cases | | WebKit has no Chromium CDP endpoint; Chromium ran all eight cases. |
| Selecting another enumerated browser font family | | The current website advertises only its CSS default family; available family and changed size/colors were checked. |
| Toolstrip inherited keyboard shortcuts | | Explicit known conflict excluded by SOP section 3.2 and `<GacUI repo>/Project.md`; point/menu commands were exercised. |
| Independent Core/renderer desktop clipboards | | Single locked machine; no independent-desktop isolation claim. |
| Wasm, Linux and Windows matrices | | Outside this macOS cross-platform invocation. |
