#include "Window.h"
#include "Clipboard.h"
#include "../Mac/NativeWindow/OSX/CoreGraphics/CoreGraphicsApp.h"
#include <clocale>

using namespace vl;
using namespace vl::presentation;

@interface GacScene : UIResponder<UIWindowSceneDelegate>
@property(nonatomic, strong) UIWindow* window;
@end

@interface GacApp : UIResponder<UIApplicationDelegate>
@end
@implementation GacApp
@end

namespace vl::presentation::ios
{
    class Controller final : public Object, public INativeController, public INativeWindowService,
        public INativeScreenService, public INativeResourceService, public INativeInputService,
        public INativeDialogService, public INativeClipboardService
    {
        SharedCallbackService callbacks;
        SharedAsyncService async;
        ios::ImageService images;
        FontProperties font;
        NSTimer* timer = nil;
        bool timerRequested = false;
        bool active = false;
        int argc;
        char** argv;
    public:
        Window window;
        Class viewClass;

        Controller(int argc, char** argv, Class viewClass) : argc(argc), argv(argv), viewClass(viewClass)
        {
            font.fontFamily = ToGacString([UIFont systemFontOfSize:17].fontName);
            font.size = 17;
            font.antialias = true;
        }
        ~Controller() { StopTimer(); }

        INativeCallbackService* CallbackService() override { return &callbacks; }
        INativeResourceService* ResourceService() override { return this; }
        INativeAsyncService* AsyncService() override { return &async; }
        INativeClipboardService* ClipboardService() override { return this; }
        INativeImageService* ImageService() override { return &images; }
        INativeScreenService* ScreenService() override { return this; }
        INativeWindowService* WindowService() override { return this; }
        INativeInputService* InputService() override { return this; }
        INativeDialogService* DialogService() override { return this; }
        INativeAutomationService* AutomationService() override { return INativeAutomationService::UnavailableService(); }
        WString GetExecutablePath() override { return ToGacString(NSBundle.mainBundle.executablePath); }

        const NativeWindowFrameConfig& GetMainWindowFrameConfig() override
        {
            static const NativeWindowFrameConfig config = {
                BoolOption::AlwaysFalse, BoolOption::AlwaysFalse, BoolOption::AlwaysFalse,
                BoolOption::AlwaysFalse, BoolOption::AlwaysFalse, BoolOption::AlwaysFalse,
                BoolOption::AlwaysFalse
            };
            return config;
        }
        const NativeWindowFrameConfig& GetNonMainWindowFrameConfig() override { return NativeWindowFrameConfig::Default; }
        INativeWindow* CreateNativeWindow(INativeWindow::WindowMode mode) override
        {
            CHECK_ERROR(mode == INativeWindow::Normal, L"Use hosted windows for popups on iOS.");
            callbacks.InvokeNativeWindowCreated(&window);
            return &window;
        }
        void DestroyNativeWindow(INativeWindow* native) override
        {
            window.CancelTouches(PointSequenceEndReason::Canceled_WindowDestroyed);
            callbacks.InvokeNativeWindowDestroying(native);
        }
        INativeWindow* GetMainWindow() override { return &window; }
        INativeWindow* GetWindow(NativePoint location) override
        {
            return window.IsVisible() && window.GetBounds().Contains(location) ? &window : nullptr;
        }
        void Run(INativeWindow*) override
        {
            UIApplicationMain(argc, argv, nil, NSStringFromClass(GacApp.class));
        }
        bool RunOneCycle() override
        {
            @autoreleasepool
            {
                CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, true);
                return window.IsVisible();
            }
        }
        vint GetScreenCount() override { return 1; }
        INativeScreen* GetScreen(vint index) override { return index == 0 ? &window : nullptr; }
        INativeScreen* GetScreen(INativeWindow*) override { return &window; }

        void SetActive(bool value)
        {
            active = value;
            if (!active) window.CancelTouches(PointSequenceEndReason::Canceled_PlatformCanceled);
            UpdateTimer();
        }
        void UpdateTimer()
        {
            if (!active || !timerRequested)
            {
                [timer invalidate];
                timer = nil;
                return;
            }
            if (timer) return;
            timer = [NSTimer timerWithTimeInterval:1.0 / 60 repeats:YES block:^(NSTimer*) {
                window.ticks++;
                async.ExecuteAsyncTasks();
                callbacks.InvokeGlobalTimer();
                [window.Content() updateEditor];
            }];
            [NSRunLoop.mainRunLoop addTimer:timer forMode:NSRunLoopCommonModes];
        }
        void StartTimer() override { timerRequested = true; UpdateTimer(); }
        void StopTimer() override { timerRequested = false; UpdateTimer(); }
        bool IsTimerEnabled() override { return timer != nil; }
        bool IsKeyPressing(VKEY) override { return false; }
        bool IsKeyToggled(VKEY) override { return false; }
        WString GetKeyName(VKEY) override { return {}; }
        VKEY GetKey(const WString&) override { return VKEY::KEY_UNKNOWN; }
        vint RegisterGlobalShortcutKey(bool, bool, bool, bool, VKEY) override { return (vint)NativeGlobalShortcutKeyResult::NotSupported; }
        bool UnregisterGlobalShortcutKey(vint) override { return false; }
        INativeCursor* GetSystemCursor(INativeCursor::SystemCursorType) override { return nullptr; }
        INativeCursor* GetDefaultSystemCursor() override { return nullptr; }
        FontProperties GetDefaultFont() override { return font; }
        void SetDefaultFont(const FontProperties& value) override { font = value; }
        void EnumerateFonts(collections::List<WString>& fonts) override
        {
            for (NSString* family in UIFont.familyNames) fonts.Add(ToGacString(family));
        }
        WString GetOSSuperKeyName() override { return L"Command"; }
        Ptr<INativeClipboardReader> ReadClipboard() override { return Ptr(new ClipboardReader); }
        Ptr<INativeClipboardWriter> WriteClipboard() override { return Ptr(new ClipboardWriter); }
        MessageBoxButtonsOutput ShowMessageBox(INativeWindow*, const WString&, const WString&, MessageBoxButtonsInput,
            MessageBoxDefaultButton, MessageBoxIcons, MessageBoxModalOptions) override
        {
            CHECK_FAIL(L"Native message boxes are unsupported on iOS.");
        }
        bool ShowColorDialog(INativeWindow*, Color&, bool, ColorDialogCustomColorOptions, Color*) override
        {
            CHECK_FAIL(L"Color dialogs are unsupported on iOS.");
        }
        bool ShowFontDialog(INativeWindow*, FontProperties&, Color&, bool, bool, bool) override
        {
            CHECK_FAIL(L"Font dialogs are unsupported on iOS.");
        }
        bool ShowFileDialog(INativeWindow*, collections::List<WString>&, vint&, FileDialogTypes, const WString&,
            const WString&, const WString&, const WString&, const WString&, FileDialogOptions) override
        {
            CHECK_FAIL(L"File dialogs are unsupported on iOS.");
        }
    };

    class HostedController final : public GuiHostedController
    {
    public:
        using GuiHostedController::GuiHostedController;
        // Prevent framework substitution of simulated desktop dialogs.
        INativeDialogService* DialogService() override { return nativeController->DialogService(); }
    };

    static Controller* controller;
    INativeController* GetIOSController() { return controller; }
}

@implementation GacScene
- (void)scene:(UIScene*)scene willConnectToSession:(UISceneSession*)session options:(UISceneConnectionOptions*)options
{
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene*)scene];
    auto root = [UIViewController new];
    root.view.backgroundColor = UIColor.blackColor;
    self.window.rootViewController = root;
    GacView* content = [ios::controller->viewClass new];
    content.host = &ios::controller->window;
    content.multipleTouchEnabled = YES;
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [root.view addSubview:content];
    auto area = root.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [content.leadingAnchor constraintEqualToAnchor:area.leadingAnchor],
        [content.trailingAnchor constraintEqualToAnchor:area.trailingAnchor],
        [content.topAnchor constraintEqualToAnchor:area.topAnchor],
        [content.bottomAnchor constraintEqualToAnchor:root.view.keyboardLayoutGuide.topAnchor]
    ]];
    [self.window makeKeyAndVisible];
}

- (void)sceneWillResignActive:(UIScene*)scene
{
    ios::controller->SetActive(false);
}

- (void)sceneDidBecomeActive:(UIScene*)scene
{
    ios::controller->SetActive(true);
}
@end

int RunIOS(int argc, char** argv, Class contentClass)
{
    @autoreleasepool
    {
        CHECK_ERROR(std::setlocale(LC_CTYPE, ""), L"Cannot initialize the character locale.");
        ios::Controller native(argc, argv, contentClass);
        ios::controller = &native;
        ios::HostedController hosted(&native);
        SetNativeController(&hosted);
        SetHostedApplication(hosted.GetHostedApplication());
        CoreGraphicsMain(&native, &hosted, false);
        SetHostedApplication(nullptr);
        SetNativeController(nullptr);
        ios::controller = nullptr;
        return 0;
    }
    return 0;
}
