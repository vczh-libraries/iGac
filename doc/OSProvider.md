# macOS OS Provider Implementation

This document describes how GacUI's platform abstraction interfaces are implemented on macOS using Cocoa and CoreGraphics. It covers the native controller, services, entry point, and overall architecture.

For window management (INativeWindow, CocoaWindow, popups, child windows), see [OSProvider_Window.md](OSProvider_Window.md).
For graphics rendering (CoreGraphics backend, element renderers, text layout), see [OSProvider_Graphics.md](OSProvider_Graphics.md).
For hosted mode (single-window rendering, virtual windows), see [OSProvider_HostedMode.md](OSProvider_HostedMode.md).

## iPhone provider

`iOS/Controller.mm` installs the UIKit controller and a hosted controller.
The regular `CoreGraphicsMain` → `GuiApplicationMain` → `GuiMain` path reaches
`UIApplicationMain` through the native window service's `Run`. A single UIKit
scene supplies the safe-area view. The main run loop executes pending
`SharedAsyncService` work and invokes the native `SharedCallbackService`
timer. The controller tracks the requested timer state separately from scene
activation. It invalidates the main run loop timer on deactivation and restores
it on activation only if still requested. This pauses the hosted render loop
and async pump together while retaining the GacUI window and current editor.

The [text input bridge](OSProvider_Window.md#iphone-text-input) handles
single-line and multiline text boxes. `iOS/Clipboard.h` implements the text
clipboard service with the general UIPasteboard and local-only writes.
Documents supply plain text. Images and rich formats are unsupported.
Native dialogs and image encoding raise unsupported-operation errors.
Global shortcuts and automation report unavailability. Desktop window
decorations are unavailable. The project force-includes
`iOS/ProcessSupport.h` only for the imported POSIX provider so an attempt
to launch a redirected child fails on iOS.

## Overview

GacUI defines a set of platform abstraction interfaces in `Import/GacUI.h`. The macOS port implements these under `Mac/`:

- `Mac/NativeWindow/OSX/` — Cocoa windowing system (controller, window, input, view)
- `Mac/NativeWindow/OSX/ServicesImpl/` — Platform services (screen, clipboard, dialog, image, input, resource)
- `Mac/NativeWindow/OSX/CoreGraphics/` — App entry point for CoreGraphics backend
- `Mac/GraphicsElement/CoreGraphics/` — CoreGraphics rendering engine (renderers, layout, resource manager)

Shared test utilities live in `MacShared/`.

## Entry Point

`<iGac repo>/MacFullControlTest/Main.mm` populates the generated window's observable
skin items through `demo::AttachFctEvents<demo::DocumentEditorBase, demo::FctSkinItem>`
in both native modes. `<iGac repo>/syncProj.sh` copies the shared composition and
document helpers from GacUI. Each selected item queues its native action and theme
refresh while preserving existing controls.
The controller-related Clock plugin registers `FullControlTest::Clock` through the
active graphics resource manager before `GuiMain`, in standard, hosted and raw
remote startup. Neither entry point registers Clock explicitly. The local entry
point retains a manual Touching attachment for `window.GetTouchingElement()` until
before window destruction. The shared remote entry point retains its Touching
collection adapter before processing protocol messages; synchronization preserves
that hook. See [raw Cocoa drawing](OSProvider_Graphics.md#raw-cocoa-drawing).

### Standard Mode — `SetupOSXCoreGraphicsRenderer()`

The standard mode entry point is `SetupOSXCoreGraphicsRenderer()` (in `CoreGraphicsApp.mm`), called from `main()`. It:

1. Calls `StartOSXNativeController()` — instantiates the Cocoa controller
2. Calls `SetNativeController(GetOSXNativeController())` — registers it as the global controller
3. Calls `CoreGraphicsMain(nativeController, nullptr, false)` — sets up the graphics resource manager, registers element renderers, and runs `GuiApplicationMain()`
4. Calls `StopOSXNativeController()` — cleans up

### Hosted Mode — `SetupOSXHostedCoreGraphicsRenderer()`

The hosted mode entry point is `SetupOSXHostedCoreGraphicsRenderer()` (in `CoreGraphicsApp.mm`). In hosted mode, the entire GacUI application runs inside a single native `NSWindow` — all sub-windows, dialogs, menus, and popups are rendered as graphics within that one window. It:

1. Calls `StartOSXNativeController()` — instantiates the Cocoa controller
2. Creates a `GuiHostedController` wrapping the native controller — virtualizes window management
3. Calls `SetNativeController(hostedController)` — registers the hosted controller as the global controller
4. Calls `SetHostedApplication(hostedController->GetHostedApplication())` — makes the hosted application interface available
5. Calls `CoreGraphicsMain(nativeController, hostedController, false)` — sets up the resource manager (wrapped in `GuiHostedGraphicsResourceManager`), registers element renderers, calls `hostedController->Initialize()`/`Finalize()`, and runs `GuiApplicationMain()`
6. Cleans up the hosted controller and calls `StopOSXNativeController()`

`GuiHostedController`, `GuiHostedGraphicsResourceManager`, and all supporting types are platform-independent and live in `GacUI.cpp`/`GacUI.h`.

### Native Remote Renderer — `SetupRawOSXCoreGraphicsRenderer()`

All three entry points delegate to `SetupOSXCoreGraphicsRendererInternal(hosted, raw)`
in `<iGac repo>/Mac/NativeWindow/OSX/CoreGraphics/CoreGraphicsApp.mm`. Before creating
the controller, this function initializes `LC_CTYPE` from the process environment
and rejects an unavailable locale. Launch with an installed UTF-8 locale, such as
`LC_ALL=en_US.UTF-8`, so native filesystem conversions preserve Unicode paths.
The native remote renderer passes `(false, true)`: it keeps the native Cocoa controller,
registers the CoreGraphics element renderers, and calls `GuiRawMain()` instead
of `GuiApplicationMain()`. `GuiRemoteRendererSingle` owns the real native window
and renders the Core's protocol output there. The remote Core uses hosted
virtual windows; the native renderer does not wrap its controller in hosted mode.

This raw entry-point mode is separate from the XML `<Raw/>` graphics element.
The element is supported in standard, hosted and native remote modes through
`CoreGraphicsResourceManager::CreateRawElement()`, which creates `GuiCocoaElement`.
Its renderer exposes the current `CGContextRef` during `Rendering`; application
`Id`/`Interpretor`/`Data` state remains in `GuiRawElementBase`. See
[raw Cocoa drawing](OSProvider_Graphics.md#raw-cocoa-drawing) for owner drawing,
remote lifecycle and the TUI restriction.

### Headless Remote Core — `SetupRemoteNativeController()`

`<iGac repo>/Mac/NativeWindow/OSX/CocoaRemoteApplication.mm` supplies the public
entry point and passes a local `CocoaClipboardService` to the packed
`SetupRemoteNativeControllerInternal`. The Core owns no Cocoa window or native
controller. Its clipboard fallback uses the macOS general pasteboard; the
Core-only `/fakeClipboard` switch instead selects GacUI's private memory clipboard.

Both endpoints allow clipboard sharing by default. Either endpoint's
`/denyClipboard` keeps reads and writes on the Core fallback. On an allowed
connection, the fallback remains active until the renderer's first snapshot,
including an empty snapshot. Subsequent reads use that in-memory snapshot;
Copy and Cut wait for the renderer's pasteboard write result. Disconnect or
renderer replacement restores the fallback until the next accepted snapshot.

External pasteboard notifications wait for the ownership count to remain stable
for 50 ms. macOS increments [`changeCount`](https://developer.apple.com/documentation/appkit/nspasteboard/changecount) when a writer clears or declares the
pasteboard, before it publishes the data, and does not increment it again for
that publication. The settling interval prevents the fast headless event loop
from caching an intermediate empty snapshot or leaving Paste disabled after an
external copy. The Cocoa timer and headless Core use the same polling logic.
Successful writes by GacUI are already complete and notify without this delay.

## GetCurrentController() vs GetOSXNativeController()

In hosted mode, `SetNativeController()` registers the `GuiHostedController` as the global controller. This means `GetCurrentController()` returns `GuiHostedController`, **not** the native `CocoaController`. The hosted controller has its own `CallbackService`, `WindowService`, etc. that manage virtual windows. Calling these from OS provider code (which operates on real Cocoa objects) produces incorrect results:

- **`CallbackService()`** — The hosted controller's callback service fires to virtual window listeners only. The native callback service fires to the hosted controller itself (which runs the hosted render loop) and to native window listeners. Calling the wrong one skips the hosted render loop entirely.
- **`WindowService()`** — The hosted controller's window service manages virtual `GuiHostedWindow` objects, not native `CocoaWindow`s.

**Rule:** All code under `Mac/` must use `GetOSXNativeController()` (declared in `CocoaNativeController.h`) to access the native controller. Test/app code (`MacShared/`, `MacTest/`, `MacFullControlTest/`) should use `GetCurrentController()` as normal, since application code is designed to work with whichever controller is active.

## INativeController — CocoaController

**File:** `Mac/NativeWindow/OSX/CocoaNativeController.mm`

`CocoaController` implements both `INativeController` and `INativeWindowService`. It owns all platform services and the list of native windows.

### Initialization

The constructor:
- Initializes `[NSApplication sharedApplication]`
- Sets the activation policy to `NSApplicationActivationPolicyRegular`
- Calls `[NSApp finishLaunching]`
- Creates all service instances

### Services

Each service is returned by the corresponding `INativeController` method:

| Service | Class | File |
|---------|-------|------|
| `CallbackService()` | `SharedCallbackService` | (GacUI built-in) |
| `AsyncService()` | `SharedAsyncService` | (GacUI built-in) |
| `InputService()` | `CocoaInputService` | `ServicesImpl/CocoaInputService.mm` |
| `ScreenService()` | `CocoaScreenService` | `ServicesImpl/CocoaScreenService.mm` |
| `ResourceService()` | `CocoaResourceService` | `ServicesImpl/CocoaResourceService.mm` |
| `ClipboardService()` | `CocoaClipboardService` | `ServicesImpl/CocoaClipboardService.mm` |
| `ImageService()` | `CocoaImageService` | `ServicesImpl/CocoaImageService.mm` |
| `DialogService()` | `CocoaDialogService` | `ServicesImpl/CocoaDialogService.mm` |
| `AutomationService()` | Mode-specific `CocoaAutomationService*` substitution | `Mac/NativeWindow/CocoaAutomationService.cpp` |

The native controller itself returns `nullptr` from `AutomationService()`.
The renderer setup functions do not install test automation. Each test
application constructs and substitutes the concrete service matching its
mode: `CocoaAutomationService` for normal multi-window applications,
`CocoaAutomationServiceHosted` for hosted applications, and
`CocoaAutomationServiceRenderer` for the native remote renderer. The
application starts its MiniHTTP endpoint after substitution, then stops the
endpoint and service before unsubstituting it. This keeps endpoint and service
lifetime in the application that owns the test scenario.

In normal multi-window mode, automation window IDs encode the `INativeWindow`
interface pointer using unsigned 64-bit decimal conversion. Lookup compares
that pointer against the interface pointers of live Cocoa windows, accounting
for the base-class offset in `CocoaWindow`.
Input targeting a popup uses its own window ID and window-local coordinates;
input without an ID targets the main window. Hosted mode uses its shared native
window and omits the ID.

### Window Management

`CocoaController` also implements `INativeWindowService`:

- `CreateNativeWindow(WindowMode)` — creates a `CocoaWindow`, fires the `NativeWindowCreated` callback (which lets the graphics resource manager install its render target), and adds it to the window list.
- `DestroyNativeWindow(window)` — fires the `NativeWindowDestroying` callback and removes the window from the list. If it is the main window, clears `mainWindow` and posts an application-defined event so a blocked `RunOneCycle()` wakes and the run loop exits.
- `Run(window)` — sets the main window, calls `Show()` on it, then repeatedly calls `RunOneCycle()` until the main window is destroyed.
- `GetWindow(NativePoint)` — finds the window at a screen coordinate by iterating all windows and checking bounds.

### Application Delegate

`CocoaApplicationDelegate` (the `NSApplicationDelegate`) creates the default macOS application menu (App menu + Window menu with standard items). It also handles `applicationDidResignActive:` to close all popups when the app loses focus.

When the application becomes active, the delegate asks `CocoaResourceService`
to read AppKit's current default interface font again. If the effective font
changed, the controller invokes `EnvironmentChanged` on the callback service
used by the current application mode. Standard applications use the native
callback service, while hosted applications use the hosted controller's
callback service so `GuiApplication` refreshes every window's inherited display
font.

### Global Timer

`CocoaInputService` runs a GCD timer. Each tick calls `GlobalTimerFunc()` to post
one coalesced application-defined Cocoa event. `CocoaApplication::sendEvent:`
consumes that event, clears the pending flag, executes pending async tasks via
`SharedAsyncService`, and invokes the global timer to render windows. Both
`RunOneCycle()` and AppKit's native modal loops use this dispatch path. An
open/save panel must not consume the event without clearing the flag, which
would otherwise stop future timer posts after the panel closes.

Application callbacks run after the GCD block returns. This lets a queued task
open a hosted modal dialog while its nested event loop continues receiving timer
events, rendering and queued automation input. Calling application code inside
the GCD block would prevent the next tick from being scheduled until that modal
closes. Pending timer events are ignored while the input timer is disabled.

## Service Implementations

Brief description of each service under `Mac/NativeWindow/OSX/ServicesImpl/`:

| Service | Description |
|---------|-------------|
| **CocoaInputService** | Implements `INativeInputService`. Uses a GCD timer for periodic timer callbacks. Maps macOS key codes to VKEY codes, including Control as `ctrl` and Command as `osSuper`, and registers both modifiers for global shortcuts. The left/right Super VKEY names are `Command` and `Right Command`, including automation key commands. Tracks key state via `CGEventSource`. |
| **CocoaScreenService** | `CocoaScreen` wraps `NSScreen`; reports bounds, client bounds, name, primary status, and logical scaling `1.0`. Client bounds use `visibleFrame`, converted to the same top-down point coordinates as CocoaWindow, so popup placement excludes the menu bar and Dock. AppKit window/input coordinates are points; Retina backing scale is applied separately by the CoreGraphics drawing path. `CocoaScreenService` enumerates all screens. |
| **CocoaResourceService** | `CocoaCursor` wraps `NSCursor` with all system cursor types. Reads the current default interface font from `NSFont messageFontOfSize:0`, preserves an explicit process override from `SetDefaultFont`, enumerates fonts via `NSFontManager`, and reports `Command` as the canonical Super-key name. |
| **CocoaClipboardService** | Clipboard read/write via `NSPasteboard`. `CocoaClipboardWriter` collects text, document, and image data, declares the supported formats, and checks each write on `Submit()`. Text uses `NSPasteboardTypeString`. Documents offer the custom GacUI binary format (`com.gaclib.document`), RTF (`NSPasteboardTypeRTF`), and HTML (`NSPasteboardTypeHTML`). Standalone images and single-image document fallbacks use PNG (`NSPasteboardTypePNG`). `SetDocument()` fills missing text and image fallbacks. `CocoaClipboardReader` reads text, the custom document format, and TIFF/PNG images via `ImageService`. Each `ReadClipboard()` call creates a fresh reader that queries the current pasteboard state. |
| **CocoaDialogService** | Message boxes, color picker, font picker, file open/save dialogs using native macOS panels. |
| **CocoaImageService** | `CocoaImage` wraps `NSImage`, `CocoaImageFrame` retains the representation's `CGImageRef`, preserving its actual pixel format. Creates images from file, memory, or stream and exposes bitmap animation frames. `SaveToStream` encodes the first frame as PNG (also the `Unknown` default), BMP, GIF, JPEG, or TIFF. Unsupported formats, failed encoding and incomplete writes raise an error. Encoding is independent of remote filesystem injection. |
| **CocoaAutomationService** | Exposes control-tree automation and routes IO commands to real `CocoaWindow` instances. Hosted and native-renderer variants use the same Cocoa input path with their respective automation tree implementations. |

File-open panels allow folder navigation but return files only. Returning a
directory to a document loader violates the file-dialog contract and can cause
the loader's stream deserialization to fail.

Color-panel acceptance rounds each normalized RGBA component to the nearest
byte value. Truncating the floating-point conversion can reduce an entered
component by one, such as blue 90 becoming 89.

### Default Font

`CocoaResourceService` queries `NSFont messageFontOfSize:0` at controller
startup and whenever the application becomes active. The font's family, point
size, and bold/italic traits become GacUI `FontProperties`; there is no
hard-coded macOS font size. AppKit point sizes are logical UI units and must not
be multiplied by the screen backing scale.

The resource service publishes the refreshed value only together with
`EnvironmentChanged`, so all inherited display fonts switch consistently.
`SetDefaultFont()` remains a process-level override and prevents system
refreshes from changing the effective default for the lifetime of that resource
service. AppKit's logical system-font family (for example,
`.AppleSystemUIFont`) is added to `EnumerateFonts()` when it is not present in
`NSFontManager`'s public family list.

A remote renderer supplies this freshly queried value when the core requests
`ControllerGetFontConfig`. Starting or replacing
`RemotingTest_Rendering_macOS` therefore refreshes the core's default font. The
current remote protocol has no live default-font update event for an already
connected renderer.

## Terminal entry point

`Mac/TUI/TuiCocoaController.mm` supplies `SetupTuiCocoaRenderer()` over the shared `TuiControllerBase`. The foreground executable initializes AppKit with prohibited activation, so the terminal retains focus and no Cocoa window is created. It owns TUI resource/input adapters and ordinary Cocoa image/clipboard services. The resource adapter exposes only TuiFont, size 1, while retaining style bits. The input adapter runs the 16 ms VlppOS TUI timer; each owner-thread cycle drains AppKit events without blocking and checks pasteboard changes, including while a hosted modal is open. Titles use sanitized UTF-8 OSC output because ordinary Console output is disabled during terminal takeover.

CocoaInputService receives its callback service explicitly and registers its Carbon handler with the service instance as user data. CocoaClipboardService receives callback and image services explicitly; Submit, the Cocoa timer and the TUI pump detect pasteboard change-count transitions through CheckForUpdates. The headless Core calls PumpClipboardEvents through IGuiRemoteClipboardEventSource in its remote event loop and raises fallback notifications only while the fallback is selected. The native Cocoa controller supplies its own services, and the terminal controller supplies its own, so clipboard and global shortcuts do not require GetOSXNativeController in TUI mode. Keyboard input itself comes from the terminal protocol, independently of Carbon global shortcut registration. Command delivery depends on terminal support; SGR mouse has no Command bit.

`Test_TuiControlTest` has no automation endpoint. It uses the imported TuiSkin pair and synchronized showcase resources, with hosted popups and fake TUI dialogs supplied by GacUI. Normal Hide/Close and Stop unwind the shared controller and restore the terminal. See the upstream [TUI provider design](../../GacUI/.github/KnowledgeBase/KB_GacUI_Design_TuiPlatformProvider.md) and [terminal SOP](../../GacUI/.github/Jobs/DebugTuiControlTestSop.md).

FullControlTest calls `demo::AttachFctEvents<demo::DocumentEditorBase, demo::FctSkinItem>` once
per main window. The synchronized `<iGac repo>/Apps/FullControlTest/Source/FullControlTestEventHandlers.h/.cpp` retains
the observable skin-item initialization and attaches synchronous private load/save and
RTF/HTML export to each editor's own viewer. The native remote entry point reads
the shared opt-in `/remoteDT`, `/remoteLocale` and `/remoteFS` arguments; all three
demo capabilities are false unless explicitly requested.

The synchronized TUI entry point similarly calls `AttachTuiEvents` once. Its image
labels retain decoded data, and its saving model restores image runs for the shared
private/RTF/HTML formats. Binary-loaded images use the pathless label form. This
does not add a terminal image renderer or change the platform entry point.

The native remote entry point accepts one optional `/corehost:<host>`, default localhost, through the shared GacUI parser. It passes the unbracketed hostname/IP address into the shared `StartMiniHttpClient` composition. `<iGac repo>/test.sh --app:renderer --corehost:core.example.com --port:8889` forwards the destination in foreground and `--unblock` modes. Core protocol port remains 8888; `/port` selects local renderer automation. Platform `Main.cpp` remains local while SharedArguments and GuiMain are synchronized by `<iGac repo>/syncProj.sh`.
