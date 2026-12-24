#import <Cocoa/Cocoa.h>
#include "GacUI.h"
#include "../Mac/NativeWindow/OSX/CocoaNativeController.h"
#include "../Mac/NativeWindow/OSX/CocoaWindow.h"

using namespace vl;
using namespace vl::presentation;
using namespace vl::presentation::controls;

TEST_FILE
{
    TEST_CASE(L"Disabled Cocoa owners block mouse input until re-enabled")
    {
        class Listener : public Object, public INativeWindowListener
        {
        public:
            vint clicks = 0;
            void MouseDown(NativeMouseButton, const NativeWindowMouseInfo&) override { clicks++; }
        } listener;

        auto service = osx::GetOSXNativeController()->WindowService();
        auto owner = service->CreateNativeWindow(INativeWindow::Normal);
        owner->InstallListener(&listener);
        auto window = osx::GetNativeWindow(owner);
        auto click = [window]()
        {
            auto event = [NSEvent mouseEventWithType:NSEventTypeLeftMouseDown
                location:NSMakePoint(10, 10) modifierFlags:0 timestamp:0 windowNumber:window.windowNumber
                context:nil eventNumber:1 clickCount:1 pressure:1];
            [window.contentView mouseDown:event];
        };
        click();
        auto before = listener.clicks;
        owner->Disable();
        click();
        auto disabled = listener.clicks;
        owner->Enable();
        click();
        owner->UninstallListener(&listener);
        service->DestroyNativeWindow(owner);
        TEST_ASSERT(before == 1);
        TEST_ASSERT(disabled == 1);
        TEST_ASSERT(listener.clicks == 2);
    });
}

void VerifyNativeModalTimer()
{
    class Listener : public Object, public INativeControllerListener
    {
    public:
        vint ticks = 0;
        void GlobalTimer() override { ticks++; }
    } listener;
    auto controller = osx::GetOSXNativeController();
    auto callbacks = controller->CallbackService();
    callbacks->InstallListener(&listener);
    for (vint i = 0; i < 2; i++)
    {
        auto before = listener.ticks;
        NSAlert* alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Native modal timer regression"];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 150 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^
        {
            [NSApp abortModal];
        });
        [alert runModal];
        [[alert window] orderOut:nil];
        [alert release];
        TEST_ASSERT(listener.ticks > before);
    }
    auto before = listener.ticks;
    bool completed = false;
    GetApplication()->DelayExecuteInMainThread([&]() { completed = true; }, 100);
    while (!completed)
    {
        TEST_ASSERT(controller->WindowService()->RunOneCycle());
    }
    callbacks->UninstallListener(&listener);
    TEST_ASSERT(listener.ticks > before);
}
