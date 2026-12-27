#pragma once
#include "AppleGraphics.h"

namespace vl::presentation::ios { class Window; }
@class GacEditor;

@interface GacView : UIView
@property(nonatomic, assign) vl::presentation::ios::Window* host;
@property(nonatomic, strong) GacEditor* editor;
@end

@interface GacView (Input)
- (void)updateEditor;
- (void)finishEditing;
@end

namespace vl::presentation::ios
{
    class Window final : public Object, public INativeWindow, public INativeScreen
    {
        collections::List<INativeWindowListener*> listeners;
        NativePointInputState points;
        NativePoint caret;
        NativeSize size;
        WString title;
        INativeCursor* cursor = nullptr;
        bool enabled = true;
        bool visible = false;
        GacView* view = nil;
        CGContextRef context = nullptr;
        CGFloat scale = 1;
    public:
        vint frames = 0;
        vint ticks = 0;
        GacView* Content() const { return view; }
        void ReturnKey();
        ~Window();
        void Layout(GacView* content);
        void Touches(NSSet<UITouch*>* touches, NativePointEvent event);
        void CancelTouches(PointSequenceEndReason reason);
        vint ContactCount() const { return points.contacts.Count(); }
        CGContextRef BeginFrame();
        void EndFrame();
        void RedrawContent() override;
        bool InstallListener(INativeWindowListener* listener) override;
        bool UninstallListener(INativeWindowListener* listener) override { return listeners.Remove(listener); }

        bool IsActivelyRefreshing() override { return true; }
        NativeSize GetRenderingOffset() override { return {}; }
        Point Convert(NativePoint p) override { return {p.x.value, p.y.value}; }
        NativePoint Convert(Point p) override { return {p.x, p.y}; }
        Size Convert(NativeSize s) override { return {s.x.value, s.y.value}; }
        NativeSize Convert(Size s) override { return {s.x, s.y}; }
        Margin Convert(NativeMargin m) override { return {m.left.value, m.top.value, m.right.value, m.bottom.value}; }
        NativeMargin Convert(Margin m) override { return {m.left, m.top, m.right, m.bottom}; }

        // UIKit alone owns the geometry of the full-screen host.
        NativeRect GetBounds() override { return {{}, size}; }
        NativeRect GetClientBounds() override { return GetBounds(); }
        NativeRect GetClientBoundsInScreen() override { return GetBounds(); }
        NativeSize GetClientSize() override { return size; }
        void SetBounds(const NativeRect&) override {}
        void SetClientSize(NativeSize) override {}
        void SuggestMinClientSize(NativeSize) override {}
        WString GetName() override { return L"iPhone"; }
        bool IsPrimary() override { return true; }
        double GetScalingX() override { return scale; }
        double GetScalingY() override { return scale; }

        WString GetTitle() override { return title; }
        void SetTitle(const WString& value) override { title = value; }
        INativeCursor* GetWindowCursor() override { return cursor; }
        void SetWindowCursor(INativeCursor* value) override { cursor = value; }
        NativePoint GetCaretPoint() override { return caret; }
        void SetCaretPoint(NativePoint value) override { caret = value; }
        INativeWindow* GetParent() override { return nullptr; }
        void SetParent(INativeWindow* parent) override { CHECK_ERROR(!parent, L"Native child windows are unsupported on iOS."); }
        WindowMode GetWindowMode() override { return Normal; }
        void EnableCustomFrameMode() override {}
        void DisableCustomFrameMode() override {}
        bool IsCustomFrameModeEnabled() override { return false; }
        NativeMargin GetCustomFramePadding() override { return {}; }
        Ptr<GuiImageData> GetIcon() override { return nullptr; }
        void SetIcon(Ptr<GuiImageData>) override {}
        WindowSizeState GetSizeState() override { return Restored; }

        void Show() override;
        void ShowDeactivated() override { Show(); }
        void ShowRestored() override { Show(); }
        void ShowMaximized() override { Show(); }
        void ShowMinimized() override { CHECK_FAIL(L"Minimizing is unsupported on iOS."); }
        void Hide(bool closeWindow) override;
        bool IsVisible() override { return visible; }
        void Enable() override { enabled = true; }
        void Disable() override { enabled = false; CancelTouches(PointSequenceEndReason::Canceled_CaptureLost); }
        bool IsEnabled() override { return enabled; }
        void SetActivate() override { [view.window makeKeyWindow]; }
        bool IsActivated() override { return view.window.isKeyWindow; }
        bool IsRenderingAsActivated() override { return IsActivated(); }
        bool RequireCapture() override { return false; }
        bool ReleaseCapture() override { return false; }
        bool IsCapturing() override { return false; }

        // Native desktop decoration is absent. Hosted popups manage their own frames.
        void ShowInTaskBar() override {}
        void HideInTaskBar() override {}
        bool IsAppearedInTaskBar() override { return false; }
        void EnableActivate() override {}
        void DisableActivate() override {}
        bool IsEnabledActivate() override { return true; }
        bool GetMaximizedBox() override { return false; }
        void SetMaximizedBox(bool) override {}
        bool GetMinimizedBox() override { return false; }
        void SetMinimizedBox(bool) override {}
        bool GetBorder() override { return false; }
        void SetBorder(bool) override {}
        bool GetSizeBox() override { return false; }
        void SetSizeBox(bool) override {}
        bool GetIconVisible() override { return false; }
        void SetIconVisible(bool) override {}
        bool GetTitleBar() override { return false; }
        void SetTitleBar(bool) override {}
        bool GetTopMost() override { return false; }
        void SetTopMost(bool) override {}
        void SupressAlt() override {}
    };
}

int RunIOS(int argc, char** argv, Class contentClass);
