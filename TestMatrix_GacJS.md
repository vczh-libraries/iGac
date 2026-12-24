# Test Matrix Card 2026-12-24T03:07:42Z

## Test Matrix

| Test Item | 1st |
| --- | --- |
| [macOS][`/RPT`][`/MiniHttp`] | 2026-12-24T03:13:27Z |
| [macOS][`/FCT`][`/MiniHttp`] | 2026-12-24T03:29:09Z (fixed) |
| [macOS][`/RVMT`][`/MiniHttp`][Native `RemotingTest_RvmHost` over network] | 2026-12-24T03:16:00Z |
| [macOS][`/RVMT`][`/MiniHttp`][Native `RemotingTest_RvmHost` over stdio `/Cli:<command>`] | 2026-12-24T03:16:42Z |
| [macOS][`/RVMT`][`/MiniHttp`][GacJS browser host `?rvmhost`] | 2026-12-24T03:16:56Z |
| [macOS][`/RVMT`][`/MiniHttp`][GacJS Node `cli.js` over network] | 2026-12-24T03:17:18Z |
| [macOS][`/RVMT`][`/MiniHttp`][GacJS Node `cli.js` over stdio `/Cli:<command>`] | 2026-12-24T03:17:40Z |
| Import, code generation, build and unit tests | 2026-12-24T03:07:59Z |

## Observations and Limitations

The macOS runs used Playwright WebKit 26.0, the HTTP page on localhost and a fresh native Core for each MiniHTTP scenario. Local evidence is under `<iGac repo>/build/rpXPlat-20261223/`. Times in the matrix are UTC start times.

### Build and lifecycle

- The first import, code generation, build and 282 package tests passed. Repeating code generation produced the same files. After the clipboard fix, all 284 package tests passed. The package runner skipped Windows-only protocol tests on macOS. See `gacjs-test.log`, `web-fix/build.log` and `web-fix/test.log`.
- RPT passed the grid, document dialogs, shortcuts, renderer replacement, live takeover, detached input and normal exit. The fatal case sent one Core-authored error package. A test observer recorded the native prompt and simulated No.
- All five RVMT host configurations passed translation, replacement, takeover, idle host loss and host loss during a pending call. Each non-CLI mode rejected a second host and returned `Hello, After-Rejection!` through the original host.
- The lifecycle runs passed before and after RPC regeneration. The rebuilt browser bundle passed all 17 checks again. See `browser/lifecycle-2026-12-24T05-18-21.686Z/summary.json`.
- Installed Safari 26.5.2 opened the localhost RPT page in a dedicated tab titled Remote Protocol Test. The test closed that tab. Safari WebDriver required Allow Remote Automation, which was disabled. Its setting stayed unchanged. See `safari-check.json` and `browser/safari-rpt-check.json`.

### FullControlTest

Both editors passed list and editor persistence, 100 synthetic mouse and wheel combinations, releases outside the surface, vertical layout, the responsive modal, Raw Clock and both exit paths. Normal and forced exit returned zero and displayed the success mask.

The table identifies the per-operation logs in `browser/document-2026-12-24T<TIME>Z/`. They contain the control snapshots, selected ranges, dialog choices, serialized documents and export checks. The shared private fixture opened with the title `GacUI Remote Document — 中文 π` and two embedded images.

| UTC start | Checks and results |
| --- | --- |
| 03-52-59.665 | All 16 layout, input, capture, clock and exit groups passed across the two pages. |
| 04-12-42.281 | Fake clipboard isolation passed on both pages. External changes left Paste disabled until the internal Cut and survived the internal Paste. |
| 04-14-05.823 | Ribbon Preview and Selectable rejected typing, deletion, hyperlink edits and style changes. Editable allowed replacement. |
| 04-36-17.614 | Both pages passed formatting, font and color dialogs, image insertion and removal, hyperlink editing, context menus and edit modes. Ribbon private save and both exports passed. Five failed setups were repeated below. |
| 04-51-39.074 | Both pages passed clipboard commands and palette replacement. Selecting `GacUI` from (0,0) to (0,5) and pasting at the start produced `GacUIGacUI`. Undo, Redo, Cut, Paste, Delete and Select All produced the expected text and endpoints. |
| 04-55-21.967 | Command states, private save and reload, cancellation, RTF and HTML export and decoded image comparisons passed on both pages. |
| 05-03-28.296 | Ribbon samples and all eight styles passed. The selection survived style changes and the private file retained formatting and both images. |
| 05-21-57.706 | Toolstrip repeated all six groups with point selection. Formatting, dialogs, images, hyperlinks, context menus and modes passed. |
| 05-27-56.848 | Both read-only modes on Toolstrip rejected typing, deletion and hyperlink changes. Editable allowed the selected text to be replaced. |

For the fake route the Core used `/fakeClipboard /denyClipboard` and the page used `?remoteClipboard=false`. Toolstrip used menu and toolbar commands. The clipboard, palette, command state and persistence repeats used synthetic short and long presses for Toolstrip selections.

### Browser input

- Synthetic browser touches against the macOS Core passed Touching, TouchingList, ordinary controls and document gestures. See `browser/browser-touch-webkit-result.json` and the matching event log. Physical touch and a software keyboard were unavailable.
- Native engine text insertion, forward and reversed replacements and clipboard shortcuts passed with automatic and forced contenteditable adapters. WebKit lacks Chromium CDP composition commands. A macOS runner substituted DOM composition events for those calls. The eight editing cases and the new Cut retry case passed against live Core. They covered cancellation, preserved selections, multi-paragraph replacement, undo and redo, tab changes and Toolstrip restrictions. See `browser/browser-editing-webkit-result.json` and `browser/synthetic-editing-result.json`.
- In headed WebKit, the installed macOS Pinyin input source `SCIM.ITABC` was active when macOS sent n, i and Space at internal carets in Search and the Ribbon document. Both received literal text. `SeaAni Z` and `DocAni Z` survived a round trip through List. A plain textarea also produced no candidates or composition events. OS candidate selection, commit, replacement and cancellation remain unverified. The U.S. keyboard and original enabled sources were restored. See `browser/interactive-ime-2026-12-24T03-42-37.905Z/native-ime.json` and `ime-restore.log`.

## Issues Found and Fix

### FullControlTest system clipboard, first attempt

Four fresh Cut requests failed in WebKit with `NotAllowedError` after the round trip to Core. Core exited with status 1 and `GuiRemoteClipboardInjection#The renderer could not write the clipboard.` Both editors could already read Unicode and PNGs. WebKit supported plain text, HTML and PNG but declined the custom GacUI document type. See `browser/os-route-2026-12-24T04-57-31.263Z/result.json` and `browser/clipboard-available-types.json`.

The renderer now offers one explicit **Copy to clipboard** retry when WebKit blocks a write during a user action. Cut waits for the result. A cancellation or a second rejection still reports failure to Core. When the custom type is unavailable, the current session retains the private bytes and matches the item's text and HTML marker on Paste. Another copy of the same plain text cleared the saved styling. The controlled browser tests also verified cancellation, rejection and disconnection.

Two complete system clipboard runs passed all eight cases each with `/FCT /MiniHttp` and `?remoteClipboard=true`. Each editor enabled Paste for preconnection text, disabled it for unsupported input, restored Unicode, moved a selection once, preserved the complete styled range (0,0) to (5,29) with both images, and saved and reloaded a pasted 16×16 PNG. A separate macOS process verified the selected text. Core and renderer shared one desktop, so an independent second OS clipboard was unavailable. See `browser/os-fixed-2026-12-24T05-07-56.850Z/result.json` and `browser/os-fixed-2026-12-24T05-15-31.381Z/result.json`.

### FullControlTest setup, first attempt

The first touch probe produced no protocol events. The repeat checked the event log as well as control state. The initial clipboard, palette and command-state runs used a bare URL with only the Core fake flag. The page still selected OS sharing. Pairing both endpoints and selecting the Toolstrip file menu by its current bounds resolved these test setup failures. Toolstrip has no Ribbon style tiles. Its read-only checks use the available editing commands.

### Website startup, first attempt

The guide requested `index.js`, which returned HTTP 404. The page loads `entry.js` and `gacui.js`. Both scripts, `index.html` and `global.css` returned HTTP 200. The setup guide now names the files that the page loads.
