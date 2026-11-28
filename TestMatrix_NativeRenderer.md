# Test Matrix Card 2026-11-25T10:34:27.920Z

## Test Matrix

| Test Item | 1st |
| --- | --- |
| Build / resource generation / import / sync | 2026-11-25T15:34Z (final import → sync → build all exit 0; all 316 generated-file hashes unchanged) |
| [macOS][Test_CppTest_Rvm][`/MiniHttp`] | 2026-11-25T13:30Z (pass; standalone normal Unicode/host rejection and exact !Exit requester code0/host code1; idle-loss and blocked-loss both terminated requester SIGABRT, blocked TCP proof captured) |
| [macOS][`/RPT`][`/MiniHttp`] | 2026-11-25T14:34Z (pass; full-build/content/replacement/normal-close and fresh Core-authored fatal passed: exact `This is a fatel error!`, retained fatal DOM, ordinary IO stopped-responding rejection, No prompt response, renderer exit0) |
| [macOS][`/FCT`][`/MiniHttp`] | 2026-11-25T14:52:00.660Z (pass; full applicable SOP, renderer replacement/takeover, complete document roundtrip with decoded image pixels, visible Close; Core and renderer exit 0) |
| [macOS][`/RVMT`][`/MiniHttp`] | 2026-11-25T13:40Z (manual/native host normal + idle/blocked-loss pass; fatal error asserted, TCP-block proof captured, requester terminated by SIGABRT as expected) |
| [macOS][`/RVMT`][`/MiniHttp /Cli:<command>`] | 2026-11-25T13:19Z (stdio/native-host normal + idle/blocked loss pass; awaited pending input, Controls probe timed out while host SIGSTOPed, host kill produced exact fatal dialog and requester SIGABRT) |

## Local baseline and detailed checks

| Test Item | 1st |
| --- | --- |
| Hello World | 2026-11-25T12:53Z (pass; `/Automation/Test_HellWorld_Cpp/Controls` returned title `Hello, world!` and `Welcome to GacUI Library!`; `!Exit` returned Queued and process exited code 0) |
| FullControlTest / standard Cocoa | 2026-11-25T15:24Z (partial; color fix verified, fonts and image insertion passed; remaining native dialogs/window checks pending an unlocked macOS session) |
| FullControlTest / hosted Cocoa | 2026-11-25T14:27:22.156Z (pass; full applicable FCT SOP including document section 3.1, palettes/responsive layouts, native global shortcut, mouse matrix, clock pixels/resize and visible queued Close; exit 0) |
| Raw Clock / standard, hosted, remote | 2026-11-25T14:53:46.043Z (hosted and remote full checks passed; remote Core pause/resume proved data-driven pixels; standard final run pending) |
| Native touch acquisition / Touching / TouchingList (excluded) |  |
| Native regression binaries | 2026-11-25T10:52Z (Raw standard 7/7; hosted 7/7; HostedModal 1/1; ImageService 1/1; Paragraph 2/2; exit 0) |
| GacUI unit tests | 2026-11-25T10:38Z (97/97 files; 2019/2019 cases; exit 0); after upstream update, provider/showcase/theme regression 3/3 files and 35/35 cases passed |

## Observations and Limitations

- Native touch acquisition, Touching/TouchingList and toolstrip point-selection section 3.2 are excluded by the job: iGac does not acquire point input. Their result remains blank. Windows UIA is unavailable on macOS; automation service, AppKit Accessibility and actual native keyboard input are recorded separately.
- Evidence is retained under <iGac repo>/build/rpXPlat-20261125. This card covers macOS only.
- Standalone and remote RVM normal runs verified Unicode, second-host rejection and the required requester/host exit behavior. Remote normal runs also verified renderer replacement and concurrent takeover. Idle and blocked host-loss variants passed for standalone, manual remote and auto-launched stdio remote; blocked runs proved an outstanding RPC before killing the accepted host. Requesters terminated with SIGABRT as required; remote renderers displayed the exact Core-authored fatal error.
- The first Hello and fatal-dialog attempts encountered occupied port 8888 and denied Accessibility access. After the port handoff and a usable native session, Hello passed through Controls and exited with code 0; all fatal variants were completed. No source defect was established by those setup failures.
- Intentional crashes can leave an AppKit restoration dialog on the next launch. The owned application's restoration dialog was identified and dismissed before the standalone normal rerun. Fatal dialogs were matched by exact text across UserNotificationCenter windows, avoiding an unrelated permission prompt.
- Hosted document checks have completed context/Ribbon/keyboard clipboard routes; effects/alignment; font, foreground and background cancel/accept; image insertion/undo/redo/private persistence; all hyperlink routes and Preview activation; Preview/Selectable mutation rejection; sample controls; and palette retention. Context-menu dismissal, viewport-edge placement and scrolled selection were checked. All eight styles passed effective formatting assertions, wide inline/dropdown and narrow collapsed-group choices, scrolling, unchanged selection and idempotence. Private roundtrip plus nonempty Unicode/image RTF and HTML exports passed.
- Hosted vertical Layout checks passed all four palette transitions with exact editor, checkbox and choice retention, five-pixel button gap, actual main-window resizing and Up/Down/ALT access keys. Evidence: <iGac repo>/build/rpXPlat-20261125/native-agent/native-hosted-layout-reviewed.json.
- Hosted responsive modal passed all four appearances in both directions and repeated transitions. Every appearance realized all 24 film/director pairs; compact rows returned to 27 pixels from detailed 106. The client starts at 240×320 (template content 224×276), footer widths match and top padding is five pixels. Account scrolling retained 32×32 images; screenshot pixels showed exactly one selected green menu arrow after menu and list selection. OK, Cancel and title Close restored the owner and fresh size; Ember reopen passed. Evidence: <iGac repo>/build/rpXPlat-20261125/native-agent/native-hosted-responsive-reviewed.json (25 checkpoints).
- Hosted actual OS Ctrl+Q, Ctrl+Option+Command+Q and background Ctrl+Shift+Option+Command+Q passed. Carbon F8 also reached both background TUI applications while the native FCT had focus. The complete 40 button/double-click and 32 wheel modifier cases passed. Raw Clock showed changing HH:mm:ss and hand pixels, white/cyan/green/yellow strokes with dark outlines, Elements return, 900×700 resizing, and Ember continued updates. Visible queued Close exited 0.

- Remote FCT repeated the full applicable document, layout and responsive suites through renderer IO, including all 25 responsive checkpoints. Both renderer replacement and concurrent takeover retained Search/document state and rejected detached input. Mouse/shortcut checks and Raw Clock passed again after takeover. Pausing Core froze renderer clock pixels while its DOM remained inspectable; updates resumed after SIGCONT. Visible queued Close ended Core and renderer with code 0. Evidence: <iGac repo>/build/rpXPlat-20261125/native-agent/native-remote-*.
- Focused remote and hosted supplements combined an applied hyperlink, italic text, right alignment and a third image before private save/load. Semantic text/format/link/alignment/frame/dimension comparisons passed; HTML payloads before/after decoded to matching RGBA hashes for 16×16, 1250×500 and 256×256 images. RTF/HTML export and load/save cancel passed. Both context and Ribbon font routes changed actual family and size (22 then 26); foreground/background colors differed between routes and only the selected five characters changed. Hosted fresh-list evidence was also repeated after an execution-log overwrite. Evidence: <iGac repo>/build/rpXPlat-20261125/native-agent/native-{remote,hosted}-supplement*.

- Standard Cocoa completed initial UI and both list sequences/Clear, independent Search/document markers across tabs, context/Ribbon/keyboard clipboard and history routes, Select All, all four formatting toggles and three alignments. Pre-rebuild document evidence is retained in <iGac repo>/build/rpXPlat-20261125/native-agent/native-standard-document-before-rebuild.json. The rebuilt application passed native font cancel/accept with American Typewriter 22 and Herculanum 26, all four native foreground/background routes, selected-range and adjacent-text assertions, and three corrected color repetitions. Native context and Ribbon image cancel/accept/undo/redo each produced the expected two-to-three image transitions. Standard native file persistence and the remaining SOP groups are pending as detailed below; hosted and remote results do not stand in for those checks.

## Issues Found and Fix

- Standard Cocoa color-panel acceptance truncates fractional component conversion: requested `#22965A` becomes `#229659`. The initial failure and three fresh repeats all reproduced the blue-channel error; Accessibility fields and the native color well confirmed the requested values. Evidence: <iGac repo>/build/rpXPlat-20261125/native-agent/standard-color-rounding-repro.json. `CocoaDialogService::ShowColorDialog` now rounds normalized RGBA components to the nearest byte. Official `./build.sh` exited 0; the rebuilt application passed all four context/Ribbon foreground/background cancel/accept routes with exact requested colors and unchanged adjacent text. The three fresh repetitions also returned `#22965A` exactly; the color defect is fixed. Remaining standard SOP checks are pending desktop access.
- Harness corrections included waiting for settled popup geometry, distinguishing the Gallery popup control from an ordinary Menu, focusing the actual Easy Layout editor line, and comparing effective document formatting after XML tag normalization. Superseded partial assertions are not credited as passes.

- At 2026-11-25T15:24:32Z, macOS locked the session (`CGSSessionScreenIsLocked=Yes`). Subsequent Accessibility window references were unusable and all owned-window screenshots failed. An application sample showed an ordinary `NSSavePanel` modal loop servicing Accessibility requests, not an application deadlock. Standard private save/reload/export, remaining document and layout checks, final standard clock screenshots and visible Close are not credited as passes; verification is waiting for the session to become available. The three corrected color repeats are preserved separately in <iGac repo>/build/rpXPlat-20261125/native-agent/standard-color-rounding-fixed.json.

- Cleanup terminated the remaining owned standard FCT and leftover TUI processes after the session lock; those terminations are not credited as normal Close tests. Owned browser drivers and HTTP servers were stopped, and no test application or verification listener remained. Terminal retained window objects 115, 184 and 534 after their owned processes exited; close attempts during the locked session did not remove them. User Terminal window 43 and its tab were preserved. A test-triggered Finder automation prompt could not be dismissed while locked; the unrelated Local Networks prompt was left untouched.

## Raw Clock and Touching synchronization follow-up

- Reviewed GacUI `63585c923` against iGac `4bc5287` on 2026-11-25. The rendering changes are already ported: Clock draws a three-unit black outline beneath the two-unit white dial/hour marks and cyan/green/yellow hands; Touching draws a SkyBlue rectangle with a two-unit black border and orange (`#FF8800`) radius-16 contact rings.
- The portable Clock implementation matches `<GacUI repo>/Test/GacUISrc/Generated_FullControlTest/FullControlTestRawClockInterpretor.h/.cpp` exactly after the required framework-include adaptation. Both showcase XML files also match upstream, including removal of the fixed dark background. The native FCT, native remote renderer and Raw regression targets all compile the shared Clock implementation and its Cocoa plugin directly.
- Fresh verification completed at 2026-11-25T15:56Z: `./import.sh`, `./syncProj.sh` and `./build.sh` succeeded in that order, with no generated-source changes. `Test_RawElement /C` and `Test_RawElement /C --hosted` each reported 7/7 cases and exited 0; the native-window-only case runs its body in standard mode. These checks cover outline/border/contact pixels, 1x/2x Touching transforms and clipping, fixed-data Clock rendering, target replacement and remote attachment/repaint lifetimes. Both test processes exited. Logs: `<iGac repo>/build/raw-rendering-port-20261125/{import,sync,build,raw-native,raw-hosted}.log`.

## Remote clipboard verification — 2026-11-28

This run follows `<GacUI repo>/TODO_TASK_iGac.md`, starting from GacUI `ec765a5d1`
and iGac `574859e`, on macOS 26.5.2 (25F84), arm64. Evidence is under
`<iGac repo>/build/clipboard-20261128/`. The earlier showcase results above are
historical; this run covers the clipboard task only.

### Build and launch checks

- `<iGac repo>/import.sh`, `<iGac repo>/syncProj.sh` and the official
  `<iGac repo>/build.sh` completed in order with
  exit 0. Core linked at 2026-11-28T16:06Z. Its Main/GuiMain and SharedArguments
  match the canonical GacUI sources; renderer GuiMain matches too. The link
  inventory contains each FCT/RPT/RVMT resource, document helper and RPC
  initializer once. `nm` reports one public `SetupRemoteNativeController`, one
  packed `SetupRemoteNativeControllerInternal` and one `InitializeRpc` definition.
  Logs: `<iGac repo>/build/clipboard-20261128/{import-initial,sync-initial,build-initial}.log`
  and `<iGac repo>/build/clipboard-20261128/core-symbols.txt`.
- Eighteen launcher cases passed using unmodified copies of `<iGac repo>/test.sh`
  and `<iGac repo>/test_core.sh`, Bash 3.2 and argument-recording executable/build stand-ins in
  a directory containing spaces. Foreground and `--unblock` modes forward
  `/fakeClipboard /denyClipboard` to Core and `/denyClipboard` to the renderer.
  FCT/RPT/RVMT select the platform Core; RVMT network mode starts its host, stdio
  mode preserves one quoted `/Cli` argument and prebuilds the host, and
  `cpptest_rvm` selects the standalone requester with its network host.
  This is launcher routing evidence, not a view-model regression run.
  Evidence: `<iGac repo>/build/clipboard-20261128/launcher-results.json`.
- Real `<iGac repo>/test.sh --app:renderer --fakeClipboard`, with and without `--unblock`,
  exited 1 before launching. The native renderer executable with
  `/MiniHttp /fakeClipboard` also exited 1 before connecting.
  Evidence: `<iGac repo>/build/clipboard-20261128/native-argument-rejections.json`.
- Native sessions used `<iGac repo>/build/RemotingTest_Core/bin/RemotingTest_Core`
  with `/MiniHttp /FCT` on port 8888 and the renderer app bundle with
  `/MiniHttp /corehost:localhost /port:8889`. Connection and the first clipboard
  snapshot required no sharing prompt. The initial Core `--unblock` launch and
  the foreground matrix sessions both ran successfully; row process records
  capture the actual fake/deny arguments.
- The initial upstream unit-test target was rebuilt through its repository
  wrapper. `<GacUI repo>/Test/Linux/UnitTest/Bin/UnitTest /C /F:TestRemote_Startup.cpp`
  passed 32/32 cases and exited
  0. These include supplied/fake fallback isolation, one subscription per
  accepted connection, denied sharing, present empty text, rejected writes,
  delayed first snapshot, fallback notifications and writes during the gap,
  empty snapshots, superseded writers, late updates, disconnect restoration,
  image-only fake input in both editors, styles and embedded image persistence.
  Evidence: `<iGac repo>/build/clipboard-20261128/{unit-build,unit-startup}.log`.

### Native editor matrix

The first native runs exposed a pasteboard notification race. Real `pbcopy`
published the expected Unicode (`pbpaste` and the pasteboard client agreed), but
the Core fallback left Paste disabled on three of four copies. The ownership
count changed before the writer supplied its formats/data; reading immediately
consumed the only notification. Repeating `setString` does not change ownership
and was discarded as a test-client workaround.

`CocoaClipboardService` now waits for an external ownership change to remain
stable for 50 ms before notifying listeners. Completed GacUI writes bypass this
delay. The Cocoa timer and headless pump share this behavior. After the official
rebuild, eight real `pbcopy`/unsupported-only cycles passed on each of the Core
fallback and shared-renderer routes: all 16 Unicode values pasted exactly and
all 16 unsupported replacements disabled Paste. Evidence:
`<iGac repo>/build/clipboard-20261128/pre-fix-pbcopy/R2-pbcopy-probe.json`,
`<iGac repo>/build/clipboard-20261128/R{1,2}-probe-final.json` and
`<iGac repo>/build/clipboard-20261128/build-settled-traced.log`.

Each row uses a fresh FCT Core. On/Off columns refer to the named launcher
switches. Runtime results are recorded separately for the two editors.

| Row | Core fake | Core deny | Renderer deny | Active clipboard | Ribbon | Toolstrip |
| --- | --- | --- | --- | --- | --- | --- |
| R1 | Off | Off | Off | Renderer pasteboard | Pass | Pass |
| R2 | Off | Off | On | Core pasteboard | Pass | Pass |
| R3 | Off | On | Off | Core pasteboard | Pass | Pass |
| R4 | Off | On | On | Core pasteboard | Pass | Pass |
| R5 | On | Off | Off | Renderer pasteboard | Pass | Pass |
| R6 | On | Off | On | Core fake | Pass | Pass |
| R7 | On | On | Off | Core fake | Pass | Pass |
| R8 | On | On | On | Core fake | Pass | Pass |

- R1–R5 each passed 29 recorded checkpoints. Both editors were explicitly set
  to Editable, and editing used visible context-menu commands rather than the
  conflicting Toolstrip shortcuts. The initial OS seed preceded connection.
  Unsupported-only input disabled Paste, and a new value of the form
  `R2-Toolstrip-external-😀-中文-Ω` enabled it and pasted exactly.
- The exact-range check cut `ABCDE` from `ABCDE-tail`, leaving `-tail`; Paste at
  the end produced `-tailABCDE`, and a second Paste produced `-tailABCDEABCDE`.
  The external pasteboard contained exactly `ABCDE` after the Cut. Rich checks
  loaded `<GacUI repo>/Test/TestDocument.bin`, cut the entire selected document,
  and restored effective character styles, paragraph alignment and both images.
  Ribbon-to-Toolstrip and reverse copies used distinct appended markers.
  An external client's Unicode readback after each rich Cut also matched the
  entire expected plain-text fallback, including `中文 π` and `你好 Ω`.
- PNG-only and TIFF-only clients both supplied the 16×12 pattern. Single-image
  Copy offered `com.gaclib.document` and `public.png`; Cut/Paste retained the
  image. Decoded sRGB premultiplied RGBA matched the input, including alpha
  values 0, 85, 170 and 255. The rich fixture's 1250×500 and 256×256 images also
  retained their dimensions, alpha values and decoded pixel hashes after each
  round trip. Comparisons used image contents, not encoded file equality.
- R1 and R5 each had one subscription, 25 ordered renderer snapshots and 14
  Core write requests with 14 matching successful replies. Each exact/rich Cut
  interval contained one write; repeated Paste and Paste-state checks added no
  requests. The 14 native renderer writes equal the 14 explicit Copy/Cut
  actions, with no echo write. Core fallback data reads and writes after the
  first shared snapshot were both zero. R2–R4 had zero clipboard protocol
  messages and exactly 14 native Core writes apiece; their renderers performed
  no clipboard data reads or writes.
- R6–R8 each passed 25 checkpoints. Both editors initially had Paste disabled
  and ignored external text and unsupported-only copies. Exact-range, rich and
  single-image Cut/Paste restored private contents while the OS retained the
  client's distinct `-independent`, `-rich-independent` and
  `-image-independent` values. Neither endpoint read or wrote native clipboard
  data, and all clipboard protocol counts were zero. The eight rows
  total 220 recorded checkpoints.

Per-editor text, selection, formatting, external clipboard values and image
hashes are in `<iGac repo>/build/clipboard-20261128/R*-checks.json`; command lines
are in `<iGac repo>/build/clipboard-20261128/R*-processes.json`.
`<iGac repo>/build/clipboard-20261128/matrix-audit.json` cross-checks the completed
rows against `<iGac repo>/build/clipboard-20261128/R*-core-protocol.ndjson` and
`<iGac repo>/build/clipboard-20261128/R*-renderer-native.ndjson`.

### Separate-process peers and renderer handoff

- A standalone hosted FullControlTest editor and fresh Core/renderer sessions
  exchanged the rich fixture in both directions through each OS route. The
  shared route used `shared standalone-to-remote Ω` and
  `shared remote-to-standalone 中文`; the Core fallback route used corresponding
  `core-os` markers. All eight checkpoints preserved effective styles,
  paragraph alignment, image dimensions, decoded pixels and the distinct
  Unicode marker. The standalone peer was stopped between transfers because
  its automation service and Core both use port 8888. Results are in
  `<iGac repo>/build/clipboard-20261128/peer-shared-checks.json` and
  `<iGac repo>/build/clipboard-20261128/peer-core-os-checks.json`.
- One fake-fallback Core survived sharing A, denying B, sharing C and denying D
  renderers. B started on port 8890 while A was still running; C started on
  port 8889 while B was still running. Denying B selected the empty fake
  clipboard, then Cut/Paste retained `gap-value` while the OS retained
  `handoff-external-independent`. C's unsupported-only first snapshot disabled
  Paste, a later `handoff-renderer-after-Ω` snapshot enabled it and pasted
  correctly, and a later unsupported-only snapshot disabled it again.
  Disconnecting C immediately enabled Paste in the open menu from the fake
  fallback. Reconnecting denying D pasted `gap-value`. All six checkpoints
  passed; the trace contains two subscriptions, four ordered snapshots and
  zero Core clipboard writes.
- The native transport emitted a disconnect before each replacement connect,
  and the replaced renderer exited during takeover. No-disconnect replacement,
  delayed first snapshots, fallback writes during that delay, stale writers
  and late updates are covered by the focused startup unit tests, rather than
  claimed as manually injected native timings. Live handoff evidence is in
  `<iGac repo>/build/clipboard-20261128/handoff-checks.json` and
  `<iGac repo>/build/clipboard-20261128/handoff-core-protocol.ndjson`.

### Controlled renderer write failure and hosted cleanup

The simulated failure returns `false` from the renderer's native writer before
it touches the pasteboard. Initially, Core sent the selected `ABCDE`, received
the matching `success: false` reply and raised
`GuiRemoteClipboardInjection#The renderer could not write the clipboard.`
The external client's value was preserved, but Core then aborted: the ordinary
hosted event loop skipped window-manager cleanup while unwinding. Destroying
the main window raised a second error because the manager was still running.
The same failure occurred with a direct Toolstrip toolbar Cut, independently
of context-menu teardown. These aborts are failed checks, not successful
clipboard-error exits.

`<GacUI repo>/Source/PlatformProviders/Hosted/GuiHostedController.cpp` now uses
one scope guard to destroy hosted windows on normal return and exception
unwinding in every loop mode, retaining the original exception. Two ordinary
regression cases in `<GacUI repo>/Test/GacUISrc/UnitTest/TestRemote_Startup.cpp`
check that rejected Cut preserves the document, selection and undo history,
and that a failed loop destroys main and child windows exactly once before
propagating its error. Before the fix, the latter failed in `/D` mode while
`/C` passed. After the fix, all 34 startup cases pass under both `/C` and `/D`,
and all 17 hosted-window-manager cases pass. Evidence:
`<iGac repo>/build/clipboard-20261128/unit-cleanup-before.log`,
`<iGac repo>/build/clipboard-20261128/unit-startup-final.log`,
`<iGac repo>/build/clipboard-20261128/unit-startup-debug-final.log` and
`<iGac repo>/build/clipboard-20261128/unit-hosted-final.log`.

The rebuilt native failure check passed with one write of `ABCDE` and matching
reply ID 144, `success: false`. Core exited with code 1 and no signal. The
renderer retained `[STOPPED] Complete Control Showcase`, the exact clipboard
error in `Dom.fatalError`, and the complete `ABCDE-failure-tail` document.
The OS retained `failure-modal-choice-external-preserved`. Exact `!Exit` then
closed the renderer with code 0.

Both the rejected native write and the error dialog's No response were
simulated. Actual failures first reached a blocking
`CFUserNotificationDisplayAlert` owned by UserNotificationCenter; the locked
session did not expose the alert to System Events, so renderer automation
timed out while it awaited a choice. A temporary library captured the exact
clipboard-error message and returned No only for that specific title/message;
the real renderer then retained its fatal state. This does not claim a manual
native-dialog interaction. Evidence:
`<iGac repo>/build/clipboard-20261128/failure-modal-choice-result.json`,
`<iGac repo>/build/clipboard-20261128/failure-modal-choice-after-dom.json` and
`<iGac repo>/build/clipboard-20261128/failure-modal-choice-core-protocol.ndjson`.

### Final integration

- Upstream documentation-only commit `7eca20c40` was fast-forwarded while
  preserving the tested source changes. Codepack regenerated the GacUI release;
  `<iGac repo>/import.sh` and `<iGac repo>/syncProj.sh` then completed successfully,
  followed by the official traced build. After restoring temporary source hooks
  byte for byte, the official production build also exited 0. Logs are
  `<iGac repo>/build/clipboard-20261128/{codepack-cleanup,import-cleanup,sync-cleanup,build-cleanup-traced,build-production}.log`.
  The upstream source and generated release are committed in GacUI as
  `2e0d809bc` and `49a785dcd`, respectively.
- Final Core entry points, SharedArguments and renderer GuiMain exactly match
  their canonical upstream files. The production binaries contain no temporary
  clipboard tracing/failure hooks. The three expected Core definitions still
  link once; see `<iGac repo>/build/clipboard-20261128/core-symbols-production.txt`.
- The import refresh includes the hosted cleanup and the already-authored
  native-window listener detachment from GacUI source. Resource synchronization
  also carries the upstream TuiControlTest shortcut-label null fallback into
  its generated XML/C++ pair. No TUI runtime regression is claimed here.
- The final production binaries, without tracing, failure hooks or injected
  libraries, passed eight fresh real `pbcopy`/unsupported-format cycles on each
  OS route. Every Unicode value pasted exactly; every unsupported replacement
  disabled Paste. Visible Copy followed by `/usr/bin/pbpaste` returned exactly
  `production-shared-outgoing-😀-中文-Ω` and
  `production-core-os-outgoing-😀-中文-Ω` on the respective routes.
  A fresh fake+deny Core and denying renderer passed actual argv checks,
  initially disabled Paste in both editors, exact `ABCDE` Cut/Paste at a new
  caret, and preservation of `production-fake-deny-OS-sentinel-外部` on the OS
  pasteboard. Evidence: `<iGac repo>/build/clipboard-20261128/production-result.json`
  and `<iGac repo>/build/clipboard-20261128/production-*-checks.json`.
- All owned test apps, debuggers and the debugger authorization prompt were
  stopped. UserNotificationCenter returned no inspectable windows in the
  locked session; manual native-error-dialog dismissal is not claimed.

### Environment and evidence limits

- The desktop is locked. A direct LLDB launch probe waited for macOS developer
  authorization (`DevToolsSecurity` reported disabled); the owned debugger,
  debugserver and probe were killed. Protocol tracing therefore uses temporary
  test-composition instrumentation instead of an attached debugger.
- Only one macOS general pasteboard is available in this session. Independent
  Core/renderer desktops with clipboard synchronization disabled remain
  unavailable; same-desktop traces are recorded separately from that coverage.
