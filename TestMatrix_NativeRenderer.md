# Test Matrix Card 2026-12-24T03:07:42Z

## Test Matrix

| Test Item | 1st |
| --- | --- |
| [macOS][Test_CppTest_Rvm][`/MiniHttp`] | 2026-12-24T03:19:06Z |
| [macOS][`/RPT`][`/MiniHttp`] | 2026-12-24T03:22:18Z |
| [macOS][`/FCT`][`/MiniHttp`] | 2026-12-24T04:03:16Z |
| [macOS][`/RVMT`][`/MiniHttp`] | 2026-12-24T03:23:07Z |
| [macOS][`/RVMT`][`/MiniHttp /Cli:<command>`] | 2026-12-24T03:23:21Z |
| CodePack, import, resource sync and build | 2026-12-24T03:07:42Z |
| Native regression tests | 2026-12-24T03:24:34Z (fixed) |
| Simple | 2026-12-24T03:18:35Z |
| Local FCT | 2026-12-24T03:30:13Z (fixed) |
| Local FCT --hosted | 2026-12-24T03:30:50Z |
| Native touch acquisition |  |
| Native Touching gestures |  |
| Native TouchingList gestures |  |

## Observations and Limitations

macOS 26.5.2 arm64 ran the local, hosted and MiniHTTP targets. Times are UTC start times. Local evidence is under `<iGac repo>/build/rpXPlat-20261223/`. The Cocoa provider has no native touch support, so acquisition, Touching and TouchingList stay blank. Mouse, keyboard, wheel and Raw Clock remained in scope.

### Build and startup

CodePack, `import.sh`, `syncProj.sh` and `build.sh` passed on the initial checkout. The synchronization regenerated the view-model RPC implementation. After updating GacUI from `94d026afb` to `53d099549`, only `Import/GacUI.cpp` changed on reimport. All 48 imported files matched the upstream files after line-ending normalization. See `upstream/import-match.json` and `upstream/build.log`.

Simple launched successfully. Core defaulted to FCT and honored explicit RPT selection. The launcher forwarded the paired fake and deny clipboard flags. Each launch answered the Core Controls endpoint. See `launch-core.json`. The hosted-mode guide now identifies the platform-built Core and the separate native view-model host.

All 19 native test invocations passed on the final build. RawElement passed 7/7 in each of the standard and hosted launches. The modal tests passed 2/2, ImageService 1/1 and Paragraph 2/2. See the `native-fix/Test_*.log` files.

### Remote applications

- RPT passed 18 checks, including two sets of input checks, DataGrid and document dialogs, renderer replacement, live takeover, rejection of detached input, normal exit and a Core-authored fatal error. See `native/rpt-asserted-2026-12-24T05-29-39.730Z/result.json`.
- The standalone requester, network renderer and stdio host each passed normal operation, idle host loss and loss during a pending call. Non-CLI hosts rejected a second host. Both renderer configurations displayed `RemotingTest_RvmHost disconnected.` The native prompt observer recorded the errors and simulated No. See `native/rvm-asserted-2026-12-24T05-30-22.836Z/result.json`.

### FullControlTest

Both editors passed list population and clear, keyboard and mouse input, grid selection, editor persistence, layout, Raw Clock, palette changes and closing. The remote run also verified renderer replacement. Hosted Ribbon and Toolstrip loaded the TUI private document and saved return files. Fresh TUI loads retained all three images. See `reverse-audit.log`.

The document runs loaded `GacUI Remote Document — 中文 π` with two embedded images. The fixed selection was `GacUI` from (0,0) to (0,5). Copy, Cut, Paste, Undo, Redo, Delete and Select All produced the expected text and endpoints. Commands covered emphasis toggles, alignment, font and color changes, images, hyperlinks and context menus. Preview and Selectable rejected mutations. Editable accepted them. Ribbon also passed its shortcuts, eight styles, gallery samples and search text retention.

The following UTC times identify per-operation logs in `native/fct-current-2026-12-24T<TIME>Z/`. Native file and formatting panels have separate evidence below.

| Mode | Ribbon | Toolstrip |
| --- | --- | --- |
| Hosted | 03-33-36.280 | 03-43-03.588 |
| Remote | 04-03-04.663 | 04-15-29.633, clipboard 05-11-26.503 |
| Standard | 04-25-39.620, clipboard 04-59-08.257 | 05-00-04.652, hyperlinks 05-05-13.678, clipboard 05-10-49.579, formatting 05-17-38.376, read-only 05-19-46.005 |

Hosted and remote Toolstrip also rejected text and deletion and showed disabled Edit Hyperlink and Remove Hyperlink commands in both read-only modes. Returning to Editable allowed a selected range to be replaced. See the 05-28-51.808 and 05-29-08.078 runs.

### Native input and window behavior

GacUI automation drove the controls. macOS Accessibility exposed the showcase window and AppKit panels, but no individual controls on the hosted surface. System Events resized the actual windows to 850×625, 760×568 and their original sizes. See `native-ax-check.jsonl` and `native/desktop-1798084350680/events.json`.

The two local shortcuts produced `You pressed Ctrl+Q!` and `You pressed Ctrl+Alt+Win+Q!`. With a separate Kitty process frontmost, Ctrl+Shift+Option+Command+Q produced `You pressed Ctrl+Shift+Alt+Win+Q!`. Standard FCT used an observer to record the Core Foundation messages and simulate their default response. Hosted and remote FCT and RPT exposed their dialogs to automation. The logs are `native/desktop-1798089576803/`, `native/desktop-1798088684181/` and `native/desktop-1798088982042/`.

Responsive checks covered 24 films and directors across nine grow and shrink steps, all eight publishers, independent scrolling, natural 32×32 account images and a reachable footer. In standard mode, popup screenshots showed one green arrow at Penguin Random House, then HarperCollins, then Oxford University Press after changing the list selection. OK, Cancel and title-bar close each restored owner input and reopened at 240×320. See `native/fct-current-2026-12-24T05-19-46.005Z/standard-responsive.json`.

With the Layout page active, all three modes kept the responsive button at y=171 with a five-pixel gap below the headers as the client grew and returned to its initial height. Standard and hosted ran at 889, 959 and 889 pixels. Remote ran at 531, 601 and 531 pixels. See the actual layout logs in the 05-28-19.869, 05-28-29.629 and 05-28-38.980 runs. Hosted and remote also passed all three account arrow checks on the rendered windows at 05-25-03.493 and 05-25-38.572.

### Clipboard routing

Fresh native processes with `/fakeClipboard /denyClipboard` on Core and `/denyClipboard` on the renderer ignored external copies. Internal Cut and Paste restored the selection once at the new caret and kept the external value. Both images survived the styled copy. The system clipboard run verified the actual macOS pasteboard. Core and renderer shared one desktop, so an independent Core-side OS clipboard was unavailable. See `native/routing-2026-12-24T04-22-00.661Z/events.json`.

The standard modal used the expected Ember colors for selection, hover and press (`#C77540`, `#D2834A` and `#B66332`). The active owner border used `#B76433`. The first probe looked for that border color inside the modal. Comparison with the configured colors in `<GacUI repo>/Source/Skins/DarkSkin/Config/DarkSkinConfig.cpp` confirmed both palettes. The final app passed the owner and palette checks again. See `native-fix/modal-audit.json` and `native/fct-current-2026-12-24T05-29-28.380Z/summary.json`.

The final import, resource generation for both architectures and full CMake build succeeded in order. All 48 refreshed files matched their source exports again. See `native-fix/full.log` and `native-fix/import-match.json`.

## Issues Found and Fix

### Local FCT and native regression tests, first attempt

A click on List changed the disabled owner while Easy Layout (Responsive) remained open. A guarded macOS click reproduced the change on a fresh app without an observer. The owner lost Rebuild and gained Add 10 items. See `native/fct-current-2026-12-24T05-12-49.589Z/owner-before.json` and the matching after snapshot.

AppKit could still send mouse events to the content view when the owner could not become key. `CocoaWindow::HandleEventInternal` now checks the enabled flag before it closes popups or dispatches input. A new native test reproduced the extra click, then verified delivery before disable, suppression while disabled and delivery after enable. The real click on the disabled window also left the page unchanged. See `native-fix/reg-before.log`, `native-fix/reg-after.log` and `native/fct-current-2026-12-24T05-13-39.455Z/owner-after.json`.

### RVMT host loss, first attempt

The first probe terminated an idle host without sending another request. The repeat triggered Translate after idle loss. A separate run suspended the accepted host and verified a pending call before terminating it. All nine scenarios passed with exclusive use of port 8888.

### Native renderer clipboard, first attempt

A three-second automation read timed out during a full styled Cut. The repeat waited for the completed snapshot and recorded 4.16 seconds on Ribbon and 3.61 on Toolstrip. Each editor enabled Paste for external text, disabled it for unsupported input and re-enabled it for Unicode. An independent AppKit process found text, RTF, HTML and private data. Both editors pasted the styled document with two images and retained a standalone PNG as the third image through private save and reload. See `native/routing-2026-12-24T04-23-48.093Z/events.json`.

### Standard AppKit panels, first attempt

The hosted dialog lookup missed native panels. Accessibility queries limited to each panel's own controls allowed cancellation, acceptance and exact file checks. The Save panel sometimes kept a prior extension, so the repeat verified the full filename and directory. Selecting a font row through the accessibility selection property alone left Helvetica active. Clicking the installed family row in the owned panel changed both family and size.

The following times identify `native/panels-2026-12-24T<TIME>Z/events.json`.

| UTC start | Result |
| --- | --- |
| 04-32-08.876 | Both editors preserved contents on load and save cancellation. Each private file reopened after an intervening edit. |
| 04-32-42.644, 04-33-11.549 | Ribbon read-only checks passed. Both editors cancelled color changes without mutation and changed the selected foreground and background through both routes. |
| 04-47-53.371 | Both private files, RTF and HTML exports passed text, formatting and decoded image comparisons. |
| 04-49-06.222 | Insert Image cancellation, insertion, undo, redo and persistence passed through both routes on both pages. |
| 04-50-25.978 | Font cancellation preserved the document. American Typewriter 22 and Herculanum 26 applied to the five selected characters. |
