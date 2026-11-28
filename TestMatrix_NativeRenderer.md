# Test Matrix Card 2026-11-28T18:09:04.641Z

## Test Matrix

macOS 26.5.2 arm64; platform-built Core and Cocoa renderer; MiniHTTP only. UTC timestamps identify actual attempt starts. Completed cells cover the available checks detailed below; excluded or unavailable operations remain separately blank.

| Test Item | 1st |
| --- | --- |
| Build / resource generation / import / sync | 2026-11-28T21:10:41.823Z |
| [macOS][Test_CppTest_Rvm][`/MiniHttp`] | 2026-11-28T18:42:13.756Z |
| [macOS][`/RPT`][`/MiniHttp`] | 2026-11-28T18:32:56.768Z |
| [macOS][`/FCT`][`/MiniHttp`] | 2026-11-28T20:24:25.319Z |
| [macOS][`/RVMT`][`/MiniHttp`] | 2026-11-28T18:41:53.491Z |
| [macOS][`/RVMT`][`/MiniHttp /Cli:<command>`] | 2026-11-28T18:42:06.368Z |

## Local Baseline

| Test Item | 1st | 2nd |
| --- | --- | --- |
| [macOS][Hello World][standard Cocoa] | 2026-11-28T18:27:29Z | |
| [macOS][FullControlTest][standard Cocoa] | 2026-11-28T20:48:03.091Z X | 2026-11-28T21:22:26.274Z (fixed) |
| [macOS][FullControlTest][hosted Cocoa] | 2026-11-28T20:33:32.441Z | |
| Native touch acquisition / Touching / TouchingList / Toolstrip point scenario | | |

Native touch/point checks are explicitly excluded by the current cross-platform job and SOP section 3.2: iGac has no native touch provider. Existing mouse/keyboard and Raw Clock checks still apply. Browser touch results are recorded independently in `<iGac repo>/TestMatrix_GacJS.md`.

## Build and unit verification

The final required import → syncProj → build sequence returned 0 for every step and finished at 2026-11-28T21:22:06.970Z: `<iGac repo>/build/rpXPlat-20261128/workarea-final-build.json`. It includes both the shared selection fix and Cocoa screen-work-area fix. GacUI CodePack regenerated the owning release before import. Portable view-model host build also returned 0.

Native unit programs passed RawElement standard 7/7, RawElement hosted 7/7 (two remote-only cases return early), HostedModal 1/1, ImageService 1/1 and Paragraph 2/2: `<iGac repo>/build/rpXPlat-20261128/native-units.json`. After the shared single-line selection fix, editor keyboard 193/193, TUI provider 22/22 and grid editor 4/4 passed; details are in `<iGac repo>/TestMatrix_Tui.md`.

Final owned-process cleanup at 2026-11-28T21:26:43.085Z left no test apps or protocol/helper listeners: `<iGac repo>/build/rpXPlat-20261128/final-process-cleanup.json`.

## RPT and RVM evidence

- Native RPT passed initial UI, both local shortcuts, 152 mouse/modifier events before and after replacement, three complete grid rows/Clear, document modal dismissal, renderer replacement/concurrent takeover and detached input rejection. Normal Core/renderer exit returned 0. Fatal handling emitted exactly one Core-authored packet; the renderer retained its exact error state, rejected ordinary input, then accepted exact `!Exit` and returned 0. Evidence: `<iGac repo>/build/rpXPlat-20261128/native/rpt-asserted-2026-11-28T18-32-56.768Z/result.json`.
- All nine RVM combinations passed: network host, stdio child host and standalone requester, each with normal, idle-loss and actually blocked-call variants. Checks include Unicode RPC, rejecting a second host, replacement/takeover/detached-input handling where applicable, bounded loss and exact error delivery. Normal requester/renderer exits returned 0; the portable host intentionally returns 1 on disconnect. Standalone fatal abort is expected. Evidence: `<iGac repo>/build/rpXPlat-20261128/native/rvm-asserted-2026-11-28T18-41-53.490Z/result.json`.
- Fatal native prompt arguments were observed with an ignored, per-process observer and a simulated No response. The physical prompt was unavailable in the locked session. This is controlled prompt/error-path evidence, not physical dialog interaction.

## FCT evidence

- Remote Ribbon passed fresh lists/Clear, two retained editor markers, keyboard/mouse payloads, layout, Raw Clock lifecycle, renderer replacement/takeover/detached input and normal close. Its document stages passed clipboard, formatting/dialogs, images, exact context menus, hyperlinks, all eight effective named styles, edit modes, private/RTF/HTML persistence with decoded pixel comparisons, palette retention, read-only rejection and command states. Main suites: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-24-25.319Z/`, `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-31-09.446Z/`, `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-45-14.729Z/`.
- Hosted Ribbon passed the same applicable local page/editor stages without renderer replacement: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-33-32.441Z/` and `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-46-39.404Z/`.
- Responsive modal checks passed remote and hosted four-appearance transitions, all 24 film/director rows, eight accounts, image geometry, scrolling, close paths and palette retention. Runs: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-39-32.789Z/` and `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-41-31.960Z/`. The modal was moved to the physical host origin before resizing; an earlier request at (100,90) was correctly clamped by the smaller host. Native selected-arrow pixels remain unavailable.
- Standard Cocoa passed basic lists/markers, local shortcuts/mouse input, available layout and Raw Clock, ordinary text editors, normal close, Ribbon clipboard/formatting/styles/modes/read-only and hyperlinks. The styled fixture entered through an external GacUI private-format pasteboard client because native file panels could not be controlled. This is clipboard coverage, not native Open coverage. Evidence: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-48-03.091Z/` and `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-54-59.548Z/`.
- Actual GUI DataGrid selection checks passed remote, hosted and standard Cocoa after the source fix: select CD in ABCDE, press Up and Down without moving either range endpoint, replace with ZZ, commit ABZZE. Evidence: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-51-58.227Z/`, `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-54-28.024Z/`, `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-54-59.548Z/`.
- Both GUI editors loaded the TUI-saved three-image document while the original 123×456 source path was unavailable, retained parsed document state through List/Ember/Default, and exported private/HTML files for reverse TUI reopening: `<iGac repo>/build/rpXPlat-20261128/cross-ui-Ribbon.json`, `<iGac repo>/build/rpXPlat-20261128/cross-ui-Toolstrip.json`.
- Remote Toolstrip passed all ten document stages: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T20-57-40.371Z/`. Hosted Toolstrip passed the same stages in `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-01-35.899Z/`, with corrected command-label expectations in `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-06-47.186Z/`. Ribbon sample groups passed remote and hosted at 21:06:08 and 21:06:22 UTC; the hosted context-menu repeat also passed.
- Standard Cocoa Ribbon palette, samples and command states passed in `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-07-02.486Z/`. Standard Toolstrip clipboard, edit modes, palette and command states passed in `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-08-31.997Z/`. Both context-menu checks passed after the work-area fix below. The final Toolstrip formatting and hyperlink repeat passed 17 checks after correcting the helper's submenu caption: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-24-19.810Z/`. Available native checks finished at 2026-11-28T21:25:20.840Z.

## Limitations and exclusions

| Check | Result | Reason |
| --- | --- | --- |
| Native touch and Toolstrip point scenario | | Explicitly excluded; iGac has no native touch provider. |
| Physical/global shortcut activation | | Locked desktop. Automation local input and canonical Command labels were checked. |
| Physical native ordinary/fatal message responses | | Per-process observers recorded exact callback arguments; Default/No responses were simulated and explicitly scoped. |
| Standard Cocoa Open/Save, native color/font panel interaction | | Actual accessibility/desktop probes failed in the locked session. Hosted/remote fake dialogs were exercised; clipboard fixture loading is distinct. |
| Main native OS-window resize, wide/narrow Ribbon comparison and physical capture outside the OS window | | System Events AX inspection/resize was unavailable. Hosted responsive modal resizing and browser capture checks were independently available. |
| Native Raw Clock and selected-arrow pixel appearance | | Native screen capture failed while locked. Exact raw clock data/ticking/pause/resume and image/menu geometry were checked. |
| Standard native popup dismissal by a physical outside click | | Window-local automation dispatches native-window listeners, not Cocoa's global mouse callback; physical input is unavailable. Menu command dismissal is tested separately. |
| Toolstrip inherited keyboard shortcuts | | Explicit known conflict in `<GacUI repo>/Project.md`; visible commands are exercised. |
| Independent Core/renderer desktop clipboards | | Single locked desktop. Protocol fallback isolation is recorded below. |

## Issues Found and Fix

The TUI grid exposed a shared single-line selection defect; GUI crosschecks reproduced the corrected behavior in all three native modes. The fix and red/green unit evidence are documented in `<iGac repo>/TestMatrix_Tui.md`.

Earlier missing-Copy, compact-group, stale menu-coordinate, XML-run and clamped-modal failures were test-helper assumptions. The standard Toolstrip submenu opens on hover; its actual caption is `Set Alignment to Default (Left)`, so expecting `Default` caused an extra click that closed the menu. Corrected suites inspect current visible controls and compare semantic document state. Concurrent automation commands were serialized with explicit Core/clipboard ownership after an abandoned driver loop interfered with a later session. The initial RVM expectation of host exit 0 was corrected to the source's intentional exit 1. These helper corrections are not marked `(fixed)`.

The standard Cocoa edge-menu check also found a repeatable screen-work-area defect in both editors. The observed popup `(1307,734,241,346)` ended at y=1080 while the usable screen was y=30..990. CocoaScreen returned the full display frame for client bounds, unlike Windows rcWork. `<iGac repo>/Mac/NativeWindow/OSX/ServicesImpl/CocoaScreenService.mm` now uses visibleFrame in CocoaWindow coordinates to exclude the menu bar and Dock. After the final ordered build passed, both editors' context checks passed with popup y=644, height=346 and bottom=990. Red evidence: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-08-31.997Z/standard-popup-geometry.json`. Green evidence: `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-22-25.982Z/standard-popup-geometry.json` and `<iGac repo>/build/rpXPlat-20261128/native/fct-current-2026-11-28T21-22-46.161Z/standard-popup-geometry.json`.

## Remote clipboard verification — 2026-11-28

These are the completed results of the preceding explicitly requested `<GacUI repo>/TODO_TASK_iGac.md` task, retained here because that document links to this section. The subsequent cross-platform job recreated this card; it did not rerun the entire eight-configuration clipboard task.

| Core fake | Core deny | Renderer deny | Active clipboard | Ribbon | Toolstrip |
| --- | --- | --- | --- | --- | --- |
| Off | Off | Off | Renderer pasteboard | pass | pass |
| Off | Off | On | Core pasteboard | pass | pass |
| Off | On | Off | Core pasteboard | pass | pass |
| Off | On | On | Core pasteboard | pass | pass |
| On | Off | Off | Renderer pasteboard | pass | pass |
| On | Off | On | Core fake | pass | pass |
| On | On | Off | Core fake | pass | pass |
| On | On | On | Core fake | pass | pass |

All eight configurations in both editors passed 220 checkpoints, with external Unicode/unsupported-format notifications, exact Cut/Paste range behavior, styled paragraphs, embedded images, PNG-only/TIFF-only input, outgoing private-document plus PNG formats and decoded pixel/alpha equality. Separate-process rich peers passed both directions on both OS routes. Live renderer handoff and fake fallback restoration passed. Traces asserted one subscription per shared connection, matching write acknowledgements, no echo writes, zero Paste requests and zero clipboard messages for denied routes. Evidence is retained under `<iGac repo>/build/clipboard-20261128/`.

The observed external ownership/publication race was fixed in `<iGac repo>/Mac/NativeWindow/OSX/ServicesImpl/CocoaClipboardService.mm`: external changeCount must settle for 50 ms; completed GacUI writes notify immediately. Real pbcopy stress passed on both OS routes. A controlled rejected renderer write also exposed hosted-window cleanup during exception unwinding. `<GacUI repo>/Source/PlatformProviders/Hosted/GuiHostedController.cpp` now preserves the original clipboard failure; Core exits 1 before rejected Cut deletes the selection, with the external pasteboard unchanged. Remote startup 34/34 passed under both /C and /D; hosted window manager 17/17 passed. Retained-renderer error inspection used an explicitly simulated No response, followed by normal `!Exit`.

Those fixes were committed as iGac 4b2da51 and GacUI 2e0d809bc / 49a785dcd (generated). Independent desktop isolation remains unavailable. Same-desktop traces show no Core fallback data reads/writes during sharing. Delayed first snapshots, takeover without preceding disconnect and stale writers/updates have focused unit coverage; live transport emitted disconnect before each takeover. Native write rejection was controlled simulation, not an induced OS pasteboard denial.
