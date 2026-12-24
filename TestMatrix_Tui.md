# Test Matrix Card 2026-12-24T03:07:42Z

## Environment

| Field | Value |
| --- | --- |
| Platform / application / commit / build configuration | macOS 26.5.2 arm64, CMake, iGac 65ec6a0 with updated imports. GacUI 94d026afb initially, then 53d099549 for the clipboard image regression. |
| Terminal name / version / profile / viewport sizes | Terminal.app 2.15 Basic at 120×40, Kitty 0.48.2 with config NONE at 120×40, 100×30 and 80×25 |
| Input methods / desktop availability | Unlocked macOS desktop, System Events, Kitty send-key, UTF-8 and SGR replay, terminal text and ANSI captures |

## Test Matrix

| Test Item | 1st |
| --- | --- |
| Build / resource generation / import / sync | 2026-12-24T03:07:42Z |
| Unit tests | 2026-12-24T03:08:54Z |
| Platform launch and terminal/input capabilities | 2026-12-24T03:10:23Z |
| Startup, platform services and teardown | 2026-12-24T03:13:25Z |
| Follow-up regression checks | 2026-12-24T03:17:07Z |
| List / TextList | 2026-12-24T03:19:34Z |
| List / ListView | 2026-12-24T03:16:53Z |
| List / TreeView | 2026-12-24T03:16:09Z |
| List / BindableDataGrid | 2026-12-24T03:17:07Z |
| Refresh List / TextList | 2026-12-24T03:18:05Z |
| Refresh List / BindableTextList | 2026-12-24T03:18:05Z |
| Refresh List / ListView | 2026-12-24T03:18:05Z |
| Refresh List / BindableListView | 2026-12-24T03:18:05Z |
| Refresh List / TreeView | 2026-12-24T03:18:05Z |
| Refresh List / BindableTreeView | 2026-12-24T03:18:05Z |
| Refresh List / BindableDataGrid | 2026-12-24T03:18:05Z |
| Layout / Repeat / RepeatStack | 2026-12-24T03:19:07Z |
| Layout / Repeat / RepeatFlow | 2026-12-24T03:19:07Z |
| Layout / Repeat / SharedSize (RepeatFlow) | 2026-12-24T03:19:07Z |
| Layout / Repeat / SharedSize (TextList) | 2026-12-24T03:19:07Z |
| Layout / Responsive | 2026-12-24T03:18:10Z |
| Control / Document Editor (Toolstrip) | 2026-12-24T03:17:47Z |
| Control / TextBox / TextBox | 2026-12-24T03:19:14Z |
| Control / TextBox / TextBox (No Tab) | 2026-12-24T03:19:14Z |
| Control / TextBox / Document | 2026-12-24T03:19:14Z |
| Control / TextBox / Document (No Tab) | 2026-12-24T03:19:14Z |
| Control / Embedded Controls | 2026-12-24T03:21:56Z |
| Misc / Localization | 2026-12-24T03:19:59Z |
| Compact dialog and form layout checks | 2026-12-24T03:19:59Z |
| Misc / Dialogs / MessageDialog | 2026-12-24T03:19:59Z |
| Misc / Dialogs / ColorDialog | 2026-12-24T03:19:59Z |
| Misc / Dialogs / FontDialog | 2026-12-24T03:19:59Z |
| Misc / Dialogs / Open/Save FileDialog | 2026-12-24T03:22:28Z |
| Misc / DatePicker | 2026-12-24T03:19:59Z |
| Window Manager | 2026-12-24T03:13:25Z |
| Live palette and clipping regression | 2026-12-24T03:23:07Z |
| Exit | 2026-12-24T03:15:54Z |
| Packaged tutorial checks (when requested) |  |
| Linux/macOS legacy-terminal and Kitty comparison (when applicable) | 2026-12-24T03:10:45Z |

## Observations and Limitations

Packaged tutorials are outside this platform job.

The launcher rejected --hosted, --unblock and --port separately with status 1. The foreground launch reached List with both panes at 120×40 in Terminal.app. See `<iGac repo>/build/rpXPlat-20261223/tui-flags.txt` and `<iGac repo>/build/rpXPlat-20261223/legacy-main.txt`.

The focused GacUI build passed 220/220 cases in TestTuiProvider, TestShowcase, TestControls_Editor_Key and TestControls_List_DataGrid_CellEditor. These include pre-Show bounds, tabs, Unicode, modal close and reentrancy, title and border drawing, skin items and keyboard selection. See `<iGac repo>/build/rpXPlat-20261223/unit.log`.

Kitty captures for this run are under `<iGac repo>/build/rpXPlat-20261223/`. The ListView and TreeView runs compared the records, view fallback and right-side source changes. The three grid-asserted runs checked the date filters (3, 4, 2 and 5 rows), sort orders, editors, source rotation and column resize. All seven Refresh List pages passed 115 checks. The four repeat pages retained progress maxima of 99, 59 and 99 across the resize cycle. Responsive layouts passed 30 checks. See list-supplement-*, tui-list-final-*, grid-asserted-*, tui-refresh-asserted-*, tui-repeat-*, tui-scroll-* and tui-responsive-intermediate-*.

TextList showed 0–9, 0–19, odd and even survivors, continued numbering and right-only rotation on fresh datasets. Individual row checks remained independent in the Radio view. Only the grouped Dummy radios were exclusive. Selection survived wheel scrolling, reaching item 59, resizing and a tab change (textlist-*). Embedded Controls displayed the four argument rows, switched from FullControlTest to RemoteProtocolTest, and showed exactly “Pretend to be starting!” on RIGHT NOW. Selection and inline controls survived dismissal, 80×25 scrolling and a tab change (embedded-*).

Localization, message, color, font and date checks passed 143 assertions, plus 7 focused dialog checks in misc-full-*. Locale changes switched translated strings while POSIX formatting remained en-US. Current color and cancel/accept were verified. Custom palettes and the four inert file options are outside the fake services. The date pages kept four distinct values, leap day 2024 and the December/January boundary.

Open/Save validation used a directory with known fixture files, nested confirmations, cancellation, Chinese validation and resizing. See files-asserted-*. The separate footer and spacing audit passed on 79 captured layouts in compact-layout-audit.json. Each of the six fresh exit sessions returned 0, restored termios, mouse tracking, cursor visibility and the alternate screen, and accepted shell input. Both direct and queued Hide/Close gave one query and zero ready notifications on cancellation. Startup widths were 100, 80 and 120 (exit-asserted-*).

The Kitty tab title was Complete Control Showcase (TUI). Captures of the actual Kitty window show the embedded table, a Pink child with a continuous caption border, the restored SkyBlue page and a blinking caret after multilingual text at 80×25. See screen-*.png. These are displayed renderings, separate from injected SGR events and the ANSI cell dumps.

The initial import, resource sync and build succeeded. At GacUI 94d026afb all TUI inputs matched the early isolated build byte for byte. Of 238 compared project inputs, only RemoteViewModelTestRpc.cpp changed, outside the TUI target. See build-inputs.json.

All 25 grid cells were hovered and selected at each of 120×40, 80×25 and restored 120×40, both with a child overlapping the grid and with the grid exposed. Across both sets of 75 checks the separator glyphs and foreground/background colors matched their baselines, including intersections and trailing space. See separator-hover.json and separator-overlap.json.

The four TextBox pages exercised selection, editing, independent histories, Unicode transfer through pbcopy and pbpaste, a single literal TAB in enabled editors and traversal with it disabled. The fixed/relative panes retained independent text, font size requests kept one-cell height, and first/last markers survived scrolling at both sizes. Evidence is in editors-asserted-*, tui-document-both-* and document-relative-*.

Window checks used mouse and keyboard at 120×40, 80×25 and restored 120×40. All six themes returned to SkyBlue. Children, a grandchild, selection, expander, grid and editor history persisted through the relevant operations (window-asserted-*, palette-retention-*). TestShowcase covered observable SkinItems changes and activation counts. TestTuiProvider exercised the queued refresh of popups, title and SizeBox variants for short, empty, CJK and long captions, and wide-cell clipping.

A separate keyboard run covered each of the ten text or document fields. Tab followed by X inserted at the next stop and survived undo/redo on the enabled pages. Tab then Shift+Tab returned to the original field without text changes on the disabled pages. All ten markers survived shrinking and tab changes (tab-traversal.json, tab-check-*).

The Toolstrip run covered Copy, Cut, Paste, Undo, Redo and Delete with Unicode, exact effective formatting and paragraph alignment via exports, all three modes, hyperlink activation and removal, image deletion and undo, and all four picker cancellations. Private overwrite cancellation preserved both file and edits. Accepted overwrite, reload, repeat save, independent editor markers and RTF/HTML exports passed (toolstrip-asserted-*). WebKit decoded and compared both images at 1250×500 and 256×256 with display dimensions 220×88 and 220×220 (tui-rtf-pixel-audit.json).

The synchronized foreground build received System Events with the expected local shortcuts and exact global F8 message. The latter also arrived with Test_FullControlTest running concurrently. See kitty-native.jsonl and macos-*.txt. SGR replay covered Left, Middle and Right down/up with modifiers, movement and both wheel axes. No five-button physical mouse, standalone Alt overlays, mouse Super or independent left/right Command release order was established.

The original private file, both GUI editor saves and both fresh TUI return files matched on all eight styles, complete content and paragraph alignment, image metadata and decoded RGBA with the added image path unavailable. See cross-ui-*.json, reverse-cross-ui-*.json and cross-ui-pixel-audit.json. The TUI does not display the modified flag. The shared handler and DocumentEditorBase XML place NotifyModificationSaved after the synchronous private write only, so this aspect was checked in source.

### Pasted images after the upstream update

GacUI 53d099549 includes the new clipboard image labels. After CodePack, import and a full rebuild, all 220 cases passed again, including the additional TestShowcase assertions for image geometry and preserved data. In a fresh foreground Kitty session, Paste showed `[Image, 16 x 16]` for a standalone PNG. The private document from the macOS pasteboard showed `[Image, 1250 x 500]` and `[Image, 256 x 256]` at both 120×40 and 80×25. Undo and redo worked, and both embedded images retained their metadata and decoded pixels through private save, reload and HTML export. See toolstrip-asserted-2026-12-24T04-18-15.350Z, upstream/paste-audit.json, upstream/unit.log and screen-paste-upstream.png.

The final import, x32 and x64 resource generation, source merge and full build completed with the Cocoa input fix. See `<iGac repo>/build/rpXPlat-20261223/native-fix/full.log`.

## Issues Found and Fix

### Window Manager, Terminal.app Basic, first attempt

Two Ctrl+Option+Q tests both delivered 0x11 and opened the plain Ctrl+Q dialog. Two Ctrl+Option+Command+Q tests sent no bytes and opened no dialog. The Carbon Control+Shift+Option+Command+F8 shortcut produced the exact global dialog through generated macOS events. See `<iGac repo>/build/rpXPlat-20261223/legacy-keys.jsonl`.

## Terminal Comparisons

### Terminal comparison for Window Manager, attempt 1

| Field | Evidence |
| --- | --- |
| Host / build / configuration | 2026-12-23 local time, macOS 26.5.2 arm64, iGac 65ec6a0 plus refreshed imports. Both ran the same foreground CMake build at 120×40 with the POSIX keyboard adapter. |
| Legacy terminal attempted first | Terminal.app 2.15, Basic profile. No Option-as-Meta override or custom binding for the chords. |
| Operation and expected result | Ctrl+Q opens its plain message. Ctrl+Option+Q should remain distinct. Ctrl+Option+Command+Q opens the Ctrl+Alt+Win+Q message. Each synthetic Q press and release carried the specified modifiers together. Separate physical modifier ordering was unavailable. |
| Legacy result | System Events delivered byte 0x11 for plain Ctrl+Q and twice for Ctrl+Option+Q. All three opened the plain message. Both attempts with Command sent no bytes and opened no message. |
| Kitty retry after failure | Kitty 0.48.2 with config NONE and keyboard disambiguation. Kitty send-key triggered the plain message, left Ctrl+Alt+Q without that message, and displayed `You pressed Ctrl+Alt+Win+Q!` with Super. The same three results followed from macOS System Events directed to the verified Kitty window on the synchronized build. |
| Conclusion | Only Kitty distinguished these three generated inputs. The Carbon F8 shortcut succeeded separately in Terminal.app with no input bytes. POSIX standalone Alt overlays and SGR mouse Super are unavailable. |
| Evidence / cleanup | See `<iGac repo>/build/rpXPlat-20261223/` files `legacy-keys.jsonl`, `legacy-global.txt`, `kitty-key-*.txt`, `kitty-native.jsonl` and matching ANSI captures. Stop TUI returned zero. Terminal attributes matched on exit and the dedicated Terminal.app session was closed. Physical input remains unverified. Separate Kitty window captures cover displayed glyphs and colors. |
