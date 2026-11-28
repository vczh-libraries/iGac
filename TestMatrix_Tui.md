# Test Matrix Card 2026-11-28T18:09:04.641Z

## Environment

| Field | Value |
| --- | --- |
| Platform / application / commit / build configuration | macOS 26.5.2 arm64; Test_TuiControlTest; iGac 4b2da51 plus current imported selection fix; official build.sh |
| Terminal name / version / profile / viewport sizes | Kitty 0.48.2; isolated NONE configuration and owned remote-control sockets; fresh 100×30/80×25, normal 120×40, and resize/restoration |
| Input methods / desktop availability | Kitty-generated keys, explicit terminal byte replay, live ANSI/cell capture; locked desktop prevents physical input and displayed-appearance verification |

## Test Matrix

Timestamps are UTC attempt start times. Completed cells cover the available checks detailed below; they do not claim the separately listed unavailable physical or programmatic operations.

| Test Item | 1st | 2nd |
| --- | --- | --- |
| Build / resource generation / import / sync | 2026-11-28T20:14:01.436Z | 2026-11-28T21:10:41.823Z |
| Unit tests | 2026-11-28T18:15Z | |
| Platform launch and terminal/input capabilities | 2026-11-28T18:27:03Z | |
| Startup, platform services and teardown | 2026-11-28T19:07:24.705Z | |
| Follow-up regression checks | 2026-11-28T19:54:00.976Z X | 2026-11-28T20:31:37.877Z (fixed) |
| List / TextList | 2026-11-28T18:30:47Z X | 2026-11-28T20:30:57.927Z |
| List / ListView | 2026-11-28T19:40:24.710Z | |
| List / TreeView | 2026-11-28T19:47:14.463Z | |
| List / BindableDataGrid | 2026-11-28T19:54:00.976Z X | 2026-11-28T20:31:37.877Z (fixed) |
| Refresh List / TextList | 2026-11-28T18:57:15.050Z | |
| Refresh List / BindableTextList | 2026-11-28T18:57:15.050Z | |
| Refresh List / ListView | 2026-11-28T19:02:21.493Z | |
| Refresh List / BindableListView | 2026-11-28T19:02:21.493Z | |
| Refresh List / TreeView | 2026-11-28T18:57:15.050Z | |
| Refresh List / BindableTreeView | 2026-11-28T18:57:15.050Z | |
| Refresh List / BindableDataGrid | 2026-11-28T19:02:21.493Z | |
| Layout / Repeat / RepeatStack | 2026-11-28T19:05:21Z | |
| Layout / Repeat / RepeatFlow | 2026-11-28T19:05:21Z | |
| Layout / Repeat / SharedSize (RepeatFlow) | 2026-11-28T19:05:21Z | |
| Layout / Repeat / SharedSize (TextList) | 2026-11-28T19:05:21Z | |
| Layout / Responsive | 2026-11-28T20:09:39Z | |
| Control / Document Editor (Toolstrip) | 2026-11-28T19:30Z | 2026-11-28T21:12:22.713Z |
| Control / TextBox / TextBox | 2026-11-28T19:30:15.114Z | |
| Control / TextBox / TextBox (No Tab) | 2026-11-28T19:30:15.114Z | |
| Control / TextBox / Document | 2026-11-28T19:30:15.114Z | 2026-11-28T20:37:03.925Z |
| Control / TextBox / Document (No Tab) | 2026-11-28T19:30:15.114Z | 2026-11-28T20:37:03.925Z |
| Control / Embedded Controls | 2026-11-28T20:20Z | |
| Misc / Localization | 2026-11-28T19:34:15.745Z | |
| Compact dialog and form layout checks | 2026-11-28T20:15:34.307Z | |
| Misc / Dialogs / MessageDialog | 2026-11-28T20:15:34.307Z | |
| Misc / Dialogs / ColorDialog | 2026-11-28T20:15:34.307Z | 2026-11-28T20:28:01.831Z |
| Misc / Dialogs / FontDialog | 2026-11-28T20:15:34.307Z | 2026-11-28T20:28:01.831Z |
| Misc / Dialogs / Open/Save FileDialog | 2026-11-28T20:17:38.011Z | |
| Misc / DatePicker | 2026-11-28T19:34:28.420Z | |
| Window Manager | 2026-11-28T19:57:23.867Z | |
| Live palette and clipping regression | 2026-11-28T19:58:27.970Z | 2026-11-28T21:01:12.703Z |
| Exit | 2026-11-28T19:07:24.705Z | |
| Packaged tutorial checks (when requested) | | |
| Linux/macOS legacy-terminal and Kitty comparison (when applicable) | | |

## Observations and Limitations

### Build, input and lifecycle

- The final required import → syncProj → build sequence returned 0 for every step, finishing 2026-11-28T21:22:06.970Z after both source fixes. Evidence: `<iGac repo>/build/rpXPlat-20261128/workarea-final-build.json`.
- Provider 22/22, editor keyboard 193/193, grid cell editor 4/4 and showcase 1/1 passed. Provider coverage includes pre-Show painting, requested/physical viewport geometry, tabs at intervals four/eight, scalar clipping, label caching, title-bar border variants, palette/separators, modal close interception, reentrant close/listener removal and normal teardown. Programmatic cases absent from the showcase UI are distinguished from interactive checks. Logs: `<iGac repo>/build/rpXPlat-20261128/gacui-selection-tui-after.log`, `<iGac repo>/build/rpXPlat-20261128/gacui-selection-key-after.log`, `<iGac repo>/build/rpXPlat-20261128/gacui-selection-grid-after.log`, `<iGac repo>/build/rpXPlat-20261128/gacui-showcase-unit.log`.
- All six fresh normal exit paths passed: direct/queued Hide/Close with cancellation then acceptance, and both Stop buttons. The canceled request advances query once without ready/stop; accepted exit restores terminal state and permits a new shell command. Runs include 100×30, 80×25 and 120×40, opened/dismissed modal dialogs and exact termios/ANSI restoration. Evidence: `<iGac repo>/build/rpXPlat-20261128/exit-asserted-2026-11-28T19-07-24.705Z/summary.json`.
- The launcher's invalid TUI `--unblock`, `--hosted` and renderer-only port flags were rejected before launch. TUI remains a foreground executable with no HTTP/remote Core.
- Kitty-generated Ctrl+Q and Ctrl+Alt+Super+Q delivered their exact local shortcut dialogs. Carbon registration is separately reflected in the canonical Command global-shortcut label. SGR replay asserted Left/Middle/Right down/up, modifier readouts, movement and both wheel axes; it does not establish native mouse hardware or Super delivery. Evidence: `<iGac repo>/build/rpXPlat-20261128/window-asserted-2026-11-28T19-57-23.867Z/result.json`.

### Lists and layout

- TextList passed fresh 0–9/Clear, fresh 0–19, exact positional odd/even removal, independent source rotation, continued numbering after Clear, Text/Check/Radio modes, independent Dummy checks and exclusive Dummy radios. The final six-check selection suite verified keyboard movement, offscreen retention, last item, 80×25/120×40 and tab return: `<iGac repo>/build/rpXPlat-20261128/textlist-retention-2026-11-28T20-30-57.927Z/`. Earlier fresh datasets and mode captures are `<iGac repo>/build/rpXPlat-20261128/tui-textlist-two-result.json`, `<iGac repo>/build/rpXPlat-20261128/tui-textlist-even-result.json`, and `<iGac repo>/build/rpXPlat-20261128/tui-combo-radio-dummies-after.txt`.
- ListView checked all 29 complete four-field records in both panes, each effective Detail view, independent source rotation, full filename access, column sizing, selection and narrow scrolling: `<iGac repo>/build/rpXPlat-20261128/list-supplement-2026-11-28T19-40-24.710Z/`. TreeView checked all four roots and exact 6/4/4/4 children in both panes, collapse/expand/navigation/selection, source rotation and retention: `<iGac repo>/build/rpXPlat-20261128/list-supplement-2026-11-28T19-47-14.463Z/`.
- Grid date filters passed default, inclusive/equal/reversed boundaries; all five headers passed three-phase stable sorting. The rebuilt application then passed 60 editor/geometry checks: all column editors, reopen/model persistence, collapsed/expanded combo navigation and commit boundaries, single-line selection with Up/Down, separators, view requests, source rotation, resize and retention. Evidence: `<iGac repo>/build/rpXPlat-20261128/grid-asserted-2026-11-28T19-37-52.264Z/`, `<iGac repo>/build/rpXPlat-20261128/grid-asserted-2026-11-28T19-38-35.637Z/`, `<iGac repo>/build/rpXPlat-20261128/grid-asserted-2026-11-28T20-31-37.877Z/`.
- All seven Refresh List pages passed their mutations, data/template mapping, source separation, view/header cycles and retention. Four pages completed 101 checkpoints; the corrected remaining three completed 77: `<iGac repo>/build/rpXPlat-20261128/tui-refresh-asserted-2026-11-28T18-57-15.050Z/` and `<iGac repo>/build/rpXPlat-20261128/tui-refresh-asserted-2026-11-28T19-02-21.493Z/`.
- All four Repeat pages passed 42 checkpoints, including exact add/remove sequences, counters, 60-item content, width/scroll/selection and tab retention: `<iGac repo>/build/rpXPlat-20261128/tui-repeat-2026-11-28T19-05-21Z/`. Scroll trackers separately passed endpoint/drag/Home/End/progress checks at three sizes: `<iGac repo>/build/rpXPlat-20261128/tui-scroll-2026-11-28T19-07-58Z/`.
- Responsive passed all 30 intermediate transitions, boundaries, group counts and Unicode marker migration: `<iGac repo>/build/rpXPlat-20261128/tui-responsive-intermediate-2026-11-28T20-09-39Z/`.

### Editors and persistence

- The four TextBox/Document pages passed 82 checks for external Unicode clipboard, exact caret/range edits, independent fields, undo/redo, literal tabs/wide text, No Tab traversal, font metadata with cell height one and retention: `<iGac repo>/build/rpXPlat-20261128/editors-asserted-2026-11-28T19-30-15.114Z/`. Both Document pages additionally passed fixed-pane growth/scroll checks and 16 relative-pane checks with 40 wrapped Unicode lines, first/last access at both sizes, independent Archer/fixed peers and size changes: `<iGac repo>/build/rpXPlat-20261128/tui-document-both-2026-11-28T20-34-04Z/` and `<iGac repo>/build/rpXPlat-20261128/document-relative-2026-11-28T20-37-03.925Z/`.
- Embedded Controls selected the actual RPT combo option, activated RIGHT NOW and checked the exact `Pretend to be starting!` modal, then exercised navigation, scrolling, selection and compact/tab retention. Captures: `<iGac repo>/build/rpXPlat-20261128/tui-embedded-combo-rpt.txt`, `<iGac repo>/build/rpXPlat-20261128/tui-embedded-rpt-right-now.txt`, `<iGac repo>/build/rpXPlat-20261128/tui-embedded-rpt-retained.txt`.
- Toolstrip passed four style toggle/restore pairs, both color accept/cancel paths, font cancel, four alignments, Preview/Selectable mutation rejection, Editable replacement, hyperlink cancel/create/edit/activation/removal, all four file-picker cancellations and compact cancellation. Current suites: `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T20-36-16.371Z/`, `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T20-39-09.130Z/`, `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T20-39-38.515Z/`, `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T20-41-25.289Z/`.
- Image insertion/delete/undo asserted three → two → three actual exported images. A private reload after removing the original path displayed exactly `[Image, 123 x 456]`; a fresh TUI process retained all three images and dimensions. Evidence: `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T20-46-51.487Z/`, `<iGac repo>/build/rpXPlat-20261128/tui-cross-ui-fresh-result.json`. Both GUI cross-opens and reverse fresh TUI reloads passed after List/palette changes. All five private/HTML pairs retained the complete eight-style catalog, text/alignment, three image metadata records and identical decoded RGBA; evidence: `<iGac repo>/build/rpXPlat-20261128/cross-ui-pixel-audit.json`.
- Private-format fixture audit retained all eight style definitions, including unused styles, effective formatting/alignment and both original image dimensions/pixels. Native serialization changes PNG encoding to BMP, so decoded RGBA is compared instead of requiring identical encoded bytes: `<iGac repo>/build/rpXPlat-20261128/tui-persistence-pixel-audit.json`.

- Actual document overwrite Cancel preserved both the document and existing bytes; acceptance wrote the changed text. Modify/reload, another filename, actual RTF/HTML exports, export SelectAll verified by Delete/Undo, and independent Toolstrip/TextBox marker retention all passed six additional checks: `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T21-01-21.809Z/summary.json`.

- RTF/HTML data audit confirmed Unicode, both embedded PNG payloads, natural 1250×500 / 256×256 pixels and authored display dimensions 220×88 / 220×220: `<iGac repo>/build/rpXPlat-20261128/tui-rtf-pixel-audit.json`. The TUI does not display the Modified property; native write completion followed by NotifyModificationSaved and unchanged export modification state were checked in the shared synchronous handlers, separately from visible export/selection behavior.

- The isolated Toolstrip clipboard run passed six exact checks: external Copy/Cut, Paste once at a new caret, Undo/Redo, external Unicode pbcopy input and Delete/Undo. Evidence: `<iGac repo>/build/rpXPlat-20261128/toolstrip-asserted-2026-11-28T21-12-22.713Z/summary.json`. Clipboard ownership was serialized with native/browser checks.

### Dialogs, window management and palettes

- Localization and all four independent date values passed both locales, leap February, month/year boundaries and compact retention: `<iGac repo>/build/rpXPlat-20261128/misc-full-2026-11-28T19-34-15.745Z/`, `<iGac repo>/build/rpXPlat-20261128/misc-full-2026-11-28T19-34-28.420Z/`.
- The complete dialog suite recorded 143 checks, including 102 message cases covering both locales, seven button sets, all nine outputs, default positions and five icons; Color RGB acceptance/reopen/cancel; and simple/full Font effects, fixed terminal metrics and nested color cancellation: `<iGac repo>/build/rpXPlat-20261128/misc-full-2026-11-28T20-15-34.307Z/`. Seven supplemental checks verified all three one-row tracker handles, drag/keyboard endpoints 0/255 and nested font color acceptance/cancellation in both locales: `<iGac repo>/build/rpXPlat-20261128/misc-full-2026-11-28T20-28-01.831Z/`.
- All 24 FileDialog checks passed asynchronous known-directory enumeration, filters, single/multiple exact selection, navigation, invalid/missing paths, create/overwrite accept/cancel, default extension, Chinese prompts and compact operation: `<iGac repo>/build/rpXPlat-20261128/files-asserted-2026-11-28T20-17-38.011Z/`. These path-picker checks do not claim file writes; actual document writes are checked separately.
- A 76-case artifact audit verified natural-width centered message actions, right-aligned Color/Font/File actions and exactly one blank action row, including multiline file validation: `<iGac repo>/build/rpXPlat-20261128/compact-layout-audit.json`.
- Child/grandchild creation, movement, resize, activation, overlap, close/repaint and all seven enabled frame options passed at both sizes; disabled main-frame options remained unchanged: `<iGac repo>/build/rpXPlat-20261128/window-asserted-2026-11-28T19-57-40.788Z/`. Six palette choices plus SkyBlue restoration passed by mouse and keyboard at 120×40, 80×25 and restored 120×40, with exclusive radio state and two retained editor undo histories: `<iGac repo>/build/rpXPlat-20261128/window-asserted-2026-11-28T19-58-27.970Z/`. An additional 17-check run retained TextList selection/scroll, both expanded trees, grid sorting/column width and both editor undo histories across Pink/Purple/SkyBlue and compact/restored viewports: `<iGac repo>/build/rpXPlat-20261128/palette-retention-2026-11-28T21-01-12.703Z/`.

### Unavailable or excluded checks

| Check | Result | Reason |
| --- | --- | --- |
| Physical terminal keyboard/mouse/IME, displayed font/color/caret appearance | | Locked desktop; generated Kitty input and captured ANSI are reported separately. |
| Physical Carbon global-hotkey activation and left/right Command release orders | | Registration/canonical labels and local Kitty chords were observable; physical OS input was unavailable. |
| Native mouse buttons four/five or mouse Super from the terminal | | Current terminal delivery did not expose these; SGR replay covers only its representable payload. |
| Physical Apple Terminal versus Kitty comparison | | Actual Terminal inspection failed; see comparison below. |
| Interactive interval-eight tabs, short/empty/CJK child titles, observable SkinItems edits or queued refresh during a modal | | No showcase UI exposes these settings. Deterministic provider/showcase cases supply the stated programmatic coverage. |
| Message form explicit blank-line entry | | Its input is a single-line textbox. Multiline file prompts and provider geometry are covered separately. |
| Fake color custom-palette persistence and inert fake file options | | Not implemented by the shared fake services, as explicitly documented by the SOP. |
| Packaged tutorial checks | | Not requested; the referenced packaged target is Win32. |

## Issues Found and Fix

The grid test exposed a shared single-line editor defect: Up/Down collapsed a forward or reversed selection, so replacement inserted beside text instead of replacing the range. The existing no-effect test covered only collapsed carets, which explains why earlier Windows checks did not detect it. `<GacUI repo>/Source/Controls/TextEditorPackage/GuiDocumentCommonInterface.cpp` now consumes vertical keys before caret/selection movement in single-line mode. The existing keyboard regression now asserts both range directions and replacement text. It failed before the change and passes after it; the rebuilt TUI's full 60-check grid run also passes. Only this source fix is marked `(fixed)`.

Earlier failures from stale popup targets, fractional/cross-viewport coordinates, hidden compact Ribbon groups, insufficient scrolling, PNG-versus-BMP byte comparison and long clipped image labels were helper errors. Corrected current suites are identified above; their original captures remain in the ignored evidence directory. One early RTF export aborted with `vl::Error`; three later fresh exports passed. This did not meet the job's threshold of more than one failure in up to five attempts; the original failure remains recorded, without an unobserved source fix.

## Terminal Comparisons

### Terminal comparison local shortcut and native input availability

| Field | Required evidence |
| --- | --- |
| Host / build / configuration | macOS 26.5.2 arm64; current Test_TuiControlTest; official build; 100×30, 80×25, 120×40 |
| Legacy terminal attempted first | Apple Terminal 2.15; existing window 40 belongs to the user's active Codex session, not this test. |
| Operation and expected result | Obtain an owned terminal and native shortcut/mouse input; then compare exact local/global responses. |
| Legacy result | System Events inspection returned -1719 in the locked session. No keystrokes were injected into the user's window. |
| Kitty retry after failure | Kitty 0.48.2, isolated NONE profile/private sockets; generated Ctrl+Q and Ctrl+Alt+Super+Q produced exact local dialogs; byte replay and cell inspection completed the recorded page checks. |
| Conclusion | Physical legacy-terminal comparison unavailable. Kitty-generated local input succeeded; it does not establish physical global input or displayed colors. |
| Evidence / cleanup | `<iGac repo>/build/rpXPlat-20261128/window-asserted-2026-11-28T19-57-23.867Z/`; final cleanup at 2026-11-28T21:26:43.085Z left no test apps or test protocol/helper listeners. Owned palette terminals and remaining browser/helper processes were stopped. Evidence: `<iGac repo>/build/rpXPlat-20261128/final-palette-cleanup.json` and `<iGac repo>/build/rpXPlat-20261128/final-process-cleanup.json`. |
