#include "Window.h"

using namespace vl::presentation;

@implementation GacView

- (void)layoutSubviews
{
    [super layoutSubviews];
    if (_host && self.window && !CGRectIsEmpty(self.bounds)) _host->Layout(self);
}

- (void)touchesBegan:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event
{
    // Touches inside the editor go directly to UIKit. Resolve the previous
    // composition before the Point sequence can change the GacUI focus.
    [self finishEditing];
    _host->Touches(touches, NativePointEvent::Down);
}

- (void)touchesMoved:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event
{
    _host->Touches(touches, NativePointEvent::Update);
}

- (void)touchesEnded:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event
{
    _host->Touches(touches, NativePointEvent::Up);
    [self updateEditor];
}

- (void)touchesCancelled:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event
{
    _host->CancelTouches(PointSequenceEndReason::Canceled_PlatformCanceled);
}
@end

namespace vl::presentation::ios
{
    Window::~Window()
    {
        if (context) CGContextRelease(context);
    }

    bool Window::InstallListener(INativeWindowListener* listener)
    {
        if (listeners.Contains(listener)) return false;
        listeners.Add(listener);
        return true;
    }

    void Window::Layout(GacView* content)
    {
        NativeSize next((vint)content.bounds.size.width, (vint)content.bounds.size.height);
        auto density = content.window.screen.scale;
        if (view == content && size == next && scale == density) return;
        view = content;
        size = next;
        scale = density;
        view.contentScaleFactor = scale;
        view.contentMode = UIViewContentModeTopLeft;
        if (context) CGContextRelease(context);
        auto colors = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        context = CGBitmapContextCreate(nullptr, size.x.value * scale, size.y.value * scale, 8, 0, colors,
                                        (CGBitmapInfo)kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little);
        CGColorSpaceRelease(colors);
        CHECK_ERROR(context, L"Failed to create the iOS backing store.");
        CGContextTranslateCTM(context, 0, size.y.value * scale);
        CGContextScaleCTM(context, scale, -scale);
        for (auto listener : listeners) listener->Moved();
        Show();
    }

    CGContextRef Window::BeginFrame()
    {
        CGContextSaveGState(context);
        CGContextClearRect(context, view.bounds);
        UIGraphicsPushContext(context);
        return context;
    }

    void Window::EndFrame()
    {
        UIGraphicsPopContext();
        CGContextRestoreGState(context);
        frames++;
    }

    void Window::RedrawContent()
    {
        auto image = CGBitmapContextCreateImage(context);
        CHECK_ERROR(image, L"Failed to present the iOS backing store.");
        view.layer.contents = (__bridge id)image;
        CGImageRelease(image);
    }

    void Window::Show()
    {
        if (!view || visible) return;
        visible = true;
        view.hidden = NO;
        for (auto listener : listeners) listener->Opened();
        for (auto listener : listeners) listener->GotFocus();
    }

    void Window::Hide(bool)
    {
        if (!visible) return;
        bool cancel = false;
        for (auto listener : listeners) listener->BeforeClosing(cancel);
        if (cancel) return;
        CancelTouches(PointSequenceEndReason::Canceled_CaptureLost);
        visible = false;
        view.hidden = YES;
        for (auto listener : listeners) listener->AfterClosing();
        for (auto listener : listeners) listener->Closed();
    }

    void Window::ReturnKey()
    {
        NativeWindowKeyInfo key;
        key.code = VKEY::KEY_RETURN;
        for (auto listener : listeners) listener->KeyDown(key);
        for (auto listener : listeners) listener->KeyUp(key);
    }

    void Window::Touches(NSSet<UITouch*>* touches, NativePointEvent event)
    {
        if (!enabled || !visible) return;
        for (UITouch* touch in touches)
        {
            auto token = reinterpret_cast<vuint64_t>((__bridge void*)touch);
            // UIKit may deliver late updates for other fingers after a cancellation.
            if (event != NativePointEvent::Down && !points.contacts.Keys().Contains(token)) continue;
            auto position = [touch locationInView:view];
            NativeWindowPointInfo sample;
            sample.position = NativePoint(lround(position.x), lround(position.y));
            sample.timestamp = (vuint64_t)(touch.timestamp * 1000000);
            sample.primary = event == NativePointEvent::Down ? points.contacts.Count() == 0 : points.contacts[token].primary;
            ProcessNativePointInput(points, listeners, event, token, sample);
        }
    }

    void Window::CancelTouches(PointSequenceEndReason reason)
    {
        CancelNativePointSequence(points, listeners, reason, GetNativePointTimestamp());
        while (points.contacts.Count()) RetireNativePoint(points, points.contacts.Keys()[0]);
    }
}
