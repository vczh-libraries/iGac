//
//  OSXObjcWrapper.cpp
//  GacTest
//
//  Created by Robert Bu on 12/2/14.
//  Copyright (c) 2014 Robert Bu. All rights reserved.
//

#include "CocoaWindow.h"
#include "CocoaNativeController.h"

#import <Cocoa/Cocoa.h>
#import <Foundation/Foundation.h>

// _NSGetProgname
#import <crt_externs.h>

#import "CocoaBaseView.h"

#include "CocoaHelper.h"
#include "ServicesImpl/CocoaInputService.h"
#include "ServicesImpl/CocoaResourceService.h"

using namespace vl::presentation;

@interface CocoaWindowDelegate : NSObject<NSWindowDelegate>

@property (nonatomic) INativeWindow::WindowSizeState sizeState;
@property (assign) INativeWindow* nativeWindow;

- (id)initWithNativeWindow:(INativeWindow*)window;

- (void)reset;

@end

@interface CocoaNSWindow : NSWindow


@end

namespace vl {
    
    namespace presentation {
        
        namespace osx {

            static bool suppressClosePopups = false;
            
            CocoaWindow::CocoaWindow(INativeController* _cocoaController, WindowMode _windowMode)
                : cocoaController(_cocoaController)
                , windowMode(_windowMode)
            {
                CreateWindow();
            }
            
            CocoaWindow::~CocoaWindow()
            {
                *disposed.Obj() = true;
                if(nsWindow)
                {
                    // Clear delegate to prevent further Cocoa callbacks after destruction.
                    [nsWindow setDelegate:nil];
                    // Close the NSWindow to release it from Cocoa.
                    // Since windowShouldClose: always returns NO (we manage lifecycle),
                    // windows may still be alive at this point. Close cleans them up.
                    [nsWindow close];
                    nsWindow = nil;
                }
            }
            
            void CocoaWindow::CreateWindow()
            {
                NSWindowStyleMask windowStyle = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
                
                NSRect windowRect = NSMakeRect(0, 0, 0, 0);
                
                NSWindow* window = [[CocoaNSWindow alloc] initWithContentRect:windowRect
                                                                    styleMask:windowStyle
                                                                      backing:NSBackingStoreBuffered
                                                                        defer:YES];
                NSWindowController* controller = [[NSWindowController alloc] initWithWindow:window];
                
                [window setAcceptsMouseMovedEvents:YES];
                
                // hide on diactivate
                //[window setHidesOnDeactivate:YES];
                
                // disable auto restore...
                // which actually sucks for our usage
                [window setRestorable:NO];
                
                nsWindow = window;
                nsController = controller;
                nsDelegate = [[CocoaWindowDelegate alloc] initWithNativeWindow:this];
                [window setDelegate:nsDelegate];
                
                currentCursor = cocoaController->ResourceService()->GetDefaultSystemCursor();
            }

            bool CocoaWindow::IsActivelyRefreshing()
            {
                return true;
            }

            NativeSize CocoaWindow::GetRenderingOffset()
            {
				return { 0,0 };
            }

            NativeRect CocoaWindow::GetBounds()
            {
                NSRect nsbounds = [nsWindow frame];

                return FlipRect(nsWindow,
                                NativeRect(nsbounds.origin.x,
                                     nsbounds.origin.y,
                                     nsbounds.size.width + nsbounds.origin.x,
                                     nsbounds.size.height + nsbounds.origin.y));
            }

            void CocoaWindow::SetBounds(const NativeRect& bounds)
            {
                NativeRect newBounds = bounds;
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->Moving(newBounds, true, false);
                }
                NSRect nsbounds = NSMakeRect(newBounds.Left().value,
                                             FlipY(nsWindow, newBounds.Bottom().value),
                                             newBounds.Width().value,
                                             newBounds.Height().value);

                [nsWindow setFrame:nsbounds display:YES];
                previousBounds = GetBounds();
            }

            NativeSize CocoaWindow::GetClientSize()
            {
                return GetClientBoundsInScreen().GetSize();
            }

            void CocoaWindow::SetClientSize(NativeSize size)
            {
                if (nsWindow.contentMinSize.width < size.x.value)
                {
                    [nsWindow setContentMinSize:NSMakeSize(size.x.value, size.y.value)];
                }

                NSRect contentRect = NSMakeRect(0, 0, size.x.value, size.y.value);
                NSRect frameRect = [nsWindow frameRectForContentRect:contentRect];
                NativeRect bounds = GetBounds();
                NativeRect newBounds = NativeRect(
                    bounds.Left(),
                    bounds.Top(),
                    bounds.Left() + (vint)frameRect.size.width,
                    bounds.Top() + (vint)frameRect.size.height
                    );
                SetBounds(newBounds);
            }

            NativeRect CocoaWindow::GetClientBoundsInScreen()
            {
                NSRect contentFrame = [nsWindow contentRectForFrameRect:[nsWindow frame]];
                NSScreen* screen = GetWindowScreen(nsWindow);
                return NativeRect(
                    contentFrame.origin.x,
                    screen.frame.size.height - NSMaxY(contentFrame),
                    NSMaxX(contentFrame),
                    screen.frame.size.height - contentFrame.origin.y
                    );
            }

            WString CocoaWindow::GetTitle() 
            {
                NSString* title = [nsWindow title];
                return NSStringToWString(title);
            }

            void CocoaWindow::SetTitle(const WString& title) 
            {
                [nsWindow setTitle:WStringToNSString(title)];
            }

            INativeCursor* CocoaWindow::GetWindowCursor() 
            {
                return currentCursor;
            }

            void CocoaWindow::SetWindowCursor(INativeCursor* cursor) 
            {
                if (!cursor)
                {
                    cursor = cocoaController->ResourceService()->GetDefaultSystemCursor();
                }
                currentCursor = cursor;
                
                dynamic_cast<CocoaCursor*>(cursor)->Set();
                
                [nsWindow invalidateCursorRectsForView:nsWindow.contentView];
            }

            NativePoint CocoaWindow::GetCaretPoint()
            {
                return caretPoint;
            }
            
            void CocoaWindow::SetCaretPoint(NativePoint point)
            {
                caretPoint = point;
                
                if(nsWindow.contentView)
                    [(CocoaBaseView*)nsWindow.contentView updateIMEComposition];
            }

            INativeWindow* CocoaWindow::GetParent() 
            {
                return parentWindow;
            }

            void CocoaWindow::SetParent(INativeWindow* parent) 
            {
                CocoaWindow* cocoaParent = dynamic_cast<CocoaWindow*>(parent);
                if(parentWindow)
                {
                    [parentWindow->GetNativeWindow() removeChildWindow:nsWindow];
                    parentWindow->childWindows.Remove(this);
                }
                if(cocoaParent)
                {
                    suppressClosePopups = true;
                    [cocoaParent->GetNativeWindow() addChildWindow:nsWindow ordered:NSWindowAbove];
                    suppressClosePopups = false;
                    cocoaParent->childWindows.Add(this);
                    
                    // why prior to 10.10 this will be disabled...
                    [nsWindow setAcceptsMouseMovedEvents:YES];
                }
                parentWindow = cocoaParent;
            }

            INativeWindow::WindowMode CocoaWindow::GetWindowMode()
            {
                return windowMode;
            }

            void CocoaWindow::EnableCustomFrameMode() 
            {
                customFrameMode = true;
                [nsWindow setMovableByWindowBackground:YES];
                UpdateStyleMask();
            }

            void CocoaWindow::DisableCustomFrameMode() 
            {
                customFrameMode = false;
                [nsWindow setMovableByWindowBackground:NO];
                UpdateStyleMask();
            }

            bool CocoaWindow::IsCustomFrameModeEnabled() 
            {
                return customFrameMode;
            }

            INativeWindow::WindowSizeState CocoaWindow::GetSizeState()
            {
                CocoaWindowDelegate* delegate = (CocoaWindowDelegate*)[nsWindow delegate];
                return [delegate sizeState];
            }

            void CocoaWindow::Show() 
            {
                if(parentWindow)
                {
                    if([nsWindow styleMask] != 0)
                    {
                        // Non-borderless child windows (e.g. modal dialogs)
                        // should become key to receive keyboard input.
                        [nsWindow makeKeyAndOrderFront:nil];
                    }
                    else
                    {
                        // Borderless child windows (popups) should not steal focus.
                        [nsWindow orderFront:nil];
                    }
                    [nsWindow makeFirstResponder:nsWindow.contentView];
                }
                else
                {
                    [nsWindow makeKeyAndOrderFront:nil];
                    [nsWindow makeMainWindow];
                }
                [nsWindow.contentView setNeedsDisplay:YES];
                
                if(!opened)
                {
                    InvokeOpened();
                    opened = true;
                }
            }

            void CocoaWindow::ShowDeactivated() 
            {
                suppressClosePopups = true;
                [nsWindow orderFront:nil];
                [nsWindow makeFirstResponder:nsWindow.contentView];
                suppressClosePopups = false;

                if(!opened)
                {
                    InvokeOpened();
                    opened = true;
                }
            }

            void CocoaWindow::ShowRestored() 
            {
                // SetBounds -> Show
                SetBounds(previousBounds);
                
                [nsDelegate setSizeState:INativeWindow::Restored];
            }

            void CocoaWindow::ShowMaximized() 
            {
                NSScreen* screen = [nsWindow screen];
                
                while(!screen && [nsWindow  parentWindow])
                {
                    screen = [[nsWindow  parentWindow] screen];
                }
                if(!screen)
                    screen = [NSScreen mainScreen];
                
                previousBounds = GetBounds();
                [nsWindow setFrame:[screen visibleFrame] display:YES];
                [nsDelegate setSizeState:INativeWindow::Maximized];
                
                if(!opened)
                {
                    InvokeOpened();
                    opened = true;
                }
            }

            void CocoaWindow::ShowMinimized() 
            {
                previousBounds = GetBounds();
                [nsWindow miniaturize:nil];
            }

            void CocoaWindow::Hide(bool closeWindow)
            {
                if (windowMode != Normal && !IsVisible()) return;

                // Windows posts WM_CLOSE for normal windows and sends it for popups:
                //   1. Fires BeforeClosing/AfterClosing
                //   2. ShowWindow(SW_HIDE) — hides the window
                //   3. For non-main: skips DefWindowProc (no DestroyWindow)
                //   4. For main: DefWindowProc → DestroyWindow → WM_DESTROY → DestroyNativeWindow
                // The closeWindow argument is reserved and not used.
                // Match that behavior here.
                collections::List<CocoaWindow*> activationCandidates;
                if ([NSApp isActive] && [nsWindow isKeyWindow])
                {
                    auto candidate = parentWindow;
                    while (candidate)
                    {
                        activationCandidates.Add(candidate);
                        candidate = candidate->parentWindow;
                    }
                }
                if (InvokeClosing())
                {
                    // Cancelled
                    return;
                }
                [nsWindow orderOut:nil];
                if (activationCandidates.Count() > 0 && [NSApp isActive] && [NSApp keyWindow] == nil)
                {
                    collections::List<CocoaWindow*> windows;
                    GetAllCreatedCocoaWindows(windows);
                    for (auto candidate : activationCandidates)
                    {
                        if (windows.Contains(candidate) && candidate->IsVisible() && candidate->IsEnabled())
                        {
                            candidate->SetActivate();
                            break;
                        }
                    }
                }
                opened = false;
                InvokeClosed();
                if (cocoaController->WindowService()->GetMainWindow() == this)
                {
                    // Defer destruction to avoid deleting 'this' while still in Hide().
                    // On Windows, PostMessage(WM_CLOSE) is async — destruction
                    // happens after the caller returns.
                    auto controller = cocoaController;
                    auto self = this;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        controller->WindowService()->DestroyNativeWindow(self);
                    });
                }
            }

            bool CocoaWindow::IsVisible()
            {
                return [nsWindow isVisible];
            }

            void CocoaWindow::Enable() 
            {
                enabled = true;
            }

            void CocoaWindow::Disable() 
            {
                enabled = false;
            }

            bool CocoaWindow::IsEnabled() 
            {
                return enabled;
            }

            void CocoaWindow::SetActivate() 
            {
                [nsWindow makeKeyWindow];
                [nsWindow makeFirstResponder:nsWindow.contentView];
                if(parentWindow)
                {
                    [nsWindow orderFront:nil];
                }
            }

            bool CocoaWindow::IsActivated() 
            {
                return [nsWindow isKeyWindow];
            }

			bool CocoaWindow::IsRenderingAsActivated()
			{
				// TODO: should render as activated when
				//   is activated
				//   is a parent window of one that rendering as activated
				return IsActivated();
			}

            void CocoaWindow::ShowInTaskBar() 
            {
                // not configurable at runtime
            }

            void CocoaWindow::HideInTaskBar() 
            {
                // not configurable at runtime
            }

            bool CocoaWindow::IsAppearedInTaskBar() 
            {
                return true;
            }

            void CocoaWindow::EnableActivate() 
            {
                // not configurable
            }

            void CocoaWindow::DisableActivate() 
            {
                // not configurable
            }

            bool CocoaWindow::IsEnabledActivate() 
            {
                return true;
            }
            
            bool CocoaWindow::RequireCapture() 
            {
                // todo
                capturing = true;
                return true;
            }

            bool CocoaWindow::ReleaseCapture() 
            {
                // todo
                capturing = false;
                return true;
            }

            bool CocoaWindow::IsCapturing() 
            {
                return capturing;
            }

            bool CocoaWindow::GetMaximizedBox() 
            {
                NSWindowCollectionBehavior behavior = [nsWindow collectionBehavior];
                return behavior & NSWindowCollectionBehaviorFullScreenPrimary;
            }

            void CocoaWindow::SetMaximizedBox(bool visible) 
            {
                NSWindowCollectionBehavior behavior = [nsWindow collectionBehavior];
                if(visible)
                    behavior |= NSWindowCollectionBehaviorFullScreenPrimary;
                else
                    behavior &= ~NSWindowCollectionBehaviorFullScreenPrimary;
                [nsWindow setCollectionBehavior:behavior];
                
                [[nsWindow standardWindowButton:NSWindowZoomButton] setHidden:!visible];
            }

            bool CocoaWindow::GetMinimizedBox() 
            {
                return hasMinimizedBox;
            }

            void CocoaWindow::SetMinimizedBox(bool visible) 
            {
                hasMinimizedBox = visible;
                UpdateStyleMask();
                [[nsWindow standardWindowButton:NSWindowMiniaturizeButton] setHidden:!visible];
            }

            bool CocoaWindow::GetBorder() 
            {
                return hasBorder;
            }

            void CocoaWindow::SetBorder(bool visible) 
            {
                hasBorder = visible;
                UpdateStyleMask();
            }

            bool CocoaWindow::GetSizeBox() 
            {
                return hasSizeBox;
            }

            void CocoaWindow::SetSizeBox(bool visible) 
            {
                hasSizeBox = visible;
                UpdateStyleMask();
            }

            bool CocoaWindow::GetIconVisible() 
            {
                // no such thing
                return false;
            }

            void CocoaWindow::SetIconVisible(bool visible) 
            {
                (void)visible;
            }

            bool CocoaWindow::GetTitleBar() 
            {
                return hasBorder;
            }

            void CocoaWindow::SetTitleBar(bool visible) 
            {
                // On macOS, title bar visibility is tied to the border/titled state
                hasBorder = visible;
                UpdateStyleMask();
            }

            bool CocoaWindow::GetTopMost() 
            {
                return [nsWindow level] > NSNormalWindowLevel;
            }

            void CocoaWindow::SetTopMost(bool topmost) 
            {
                [nsWindow setLevel:topmost ? NSPopUpMenuWindowLevel : NSNormalWindowLevel];
            }

            void CocoaWindow::SupressAlt()
            {
                
            }

            bool CocoaWindow::InstallListener(INativeWindowListener* listener) 
            {
                if(listeners.Contains(listener))
                {
                    return false;
                }
                else
                {
                    listeners.Add(listener);
                    return true;
                }
            }

            bool CocoaWindow::UninstallListener(INativeWindowListener* listener) 
            {
                if(listeners.Contains(listener))
                {
                    listeners.Remove(listener);
                    return true;
                }
                else
                {
                    return false;
                }
            }
            
            void CocoaWindow::RedrawContent() 
            {
                [nsWindow.contentView setNeedsDisplay:YES];
                [nsWindow display];
            }

            NSWindow* CocoaWindow::GetNativeWindow() const
            {
                return nsWindow;
            }
            
            NSWindowController* CocoaWindow::GetNativeController() const
            {
                return nsController;
            }
            
            void CocoaWindow::SetGraphicsHandler(Interface* handler)
            {
                graphicsHandler = handler;
            }
            
            Interface* CocoaWindow::GetGraphicsHandler() const
            {
                return graphicsHandler;
            }

            void CocoaWindow::UpdateStyleMask()
            {
                bool restoreContentViewFocus = [nsWindow firstResponder] == nsWindow.contentView;
                NSWindowStyleMask styleMask = 0;
                if (customFrameMode)
                {
                    // Custom frame: borderless window, GacUI draws the frame
                    // Keep resizable if requested so the OS still handles edge resize
                    styleMask = NSWindowStyleMaskBorderless;
                    if (hasSizeBox)
                        styleMask |= NSWindowStyleMaskResizable;
                }
                else
                {
                    // System frame: use native window decorations
                    if (hasBorder)
                        styleMask |= NSWindowStyleMaskTitled | NSWindowStyleMaskClosable;
                    if (hasMinimizedBox)
                        styleMask |= NSWindowStyleMaskMiniaturizable;
                    if (hasSizeBox)
                        styleMask |= NSWindowStyleMaskResizable;
                }
                [nsWindow setStyleMask:styleMask];
                if (restoreContentViewFocus)
                {
                    [nsWindow makeFirstResponder:nsWindow.contentView];
                }
            }
            
            void CocoaWindow::InvokeMoved()
            {
                if(nsWindow.contentView)
                    [(CocoaBaseView*)nsWindow.contentView updateIMEComposition];
                
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->Moved();
                }
            }
            
            void CocoaWindow::InvokeOpened()
            {
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->Opened();
                }
            }
            
            void CocoaWindow::InvokeClosed()
            {
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->Closed();
                }
            }

            void CocoaWindow::InvokeDestroying()
            {
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->Destroying();
                }
            }

            bool CocoaWindow::InvokeClosing()
            {
                bool cancel = false;
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->BeforeClosing(cancel);
                }
                if (!cancel)
                {
                    for(vint i=0; i<listeners.Count(); ++i)
                    {
                        listeners[i]->AfterClosing();
                    }
                }
                return cancel;
            }
            
            void CocoaWindow::InvokeGotFocus()
            {
                if (!suppressClosePopups)
                {
                    ClosePopups(this);
                }
                [nsWindow makeFirstResponder:nsWindow.contentView];

                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->GotFocus();
                }
            }
            
            void CocoaWindow::InvokeLostFocus()
            {
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->LostFocus();
                }
            }
            
            NSWindow* GetNativeWindow(INativeWindow* window)
            {
                return (dynamic_cast<CocoaWindow*>(window))->GetNativeWindow();
            }
            
            NativeWindowMouseInfo CreateMouseInfo(NSWindow* window, NSEvent* event)
            {
                NativeWindowMouseInfo info{};

                auto pressedMouseButtons = [NSEvent pressedMouseButtons];
                info.left = (pressedMouseButtons & (1 << 0)) != 0;
                info.right = (pressedMouseButtons & (1 << 1)) != 0;
                info.middle = (pressedMouseButtons & (1 << 2)) != 0;

                info.ctrl = event.modifierFlags & NSEventModifierFlagControl;
                info.shift = event.modifierFlags & NSEventModifierFlagShift;
                info.alt = event.modifierFlags & NSEventModifierFlagOption;
                info.osSuper = event.modifierFlags & NSEventModifierFlagCommand;
                
                const NSRect contentRect = [window.contentView frame];
                const NSPoint p = [event locationInWindow];
                
                info.x = p.x;
                info.y = contentRect.size.height - p.y;
                
                info.nonClient = false;
                if(info.x < 0 || info.y < 0 ||
                   info.x > contentRect.size.width || info.y > contentRect.size.height)
                    info.nonClient = true;
                
                
                return info;
            }

            bool GetMouseButton(NSEvent* event, NativeMouseButton& button)
            {
                switch (event.type)
                {
                    case NSEventTypeLeftMouseDown:
                    case NSEventTypeLeftMouseUp:
                        button = NativeMouseButton::Left;
                        return true;
                    case NSEventTypeRightMouseDown:
                    case NSEventTypeRightMouseUp:
                        button = NativeMouseButton::Right;
                        return true;
                    case NSEventTypeOtherMouseDown:
                    case NSEventTypeOtherMouseUp:
                        switch (event.buttonNumber)
                        {
                            case 2:
                                button = NativeMouseButton::Middle;
                                return true;
                            case 3:
                                button = NativeMouseButton::Mouse4;
                                return true;
                            case 4:
                                button = NativeMouseButton::Mouse5;
                                return true;
                            default:
                                return false;
                        }
                    default:
                        return false;
                }
            }
            
            NativeWindowKeyInfo CreateKeyInfo(NSWindow* window, NSEvent* event)
            {
                NativeWindowKeyInfo info{};
             
                info.ctrl = event.modifierFlags & NSEventModifierFlagControl;
                info.shift = event.modifierFlags & NSEventModifierFlagShift;
                info.alt = event.modifierFlags & NSEventModifierFlagOption;
                info.osSuper = event.modifierFlags & NSEventModifierFlagCommand;
                info.capslock = event.modifierFlags & NSEventModifierFlagCapsLock;
                
                info.code = NSEventKeyCodeToGacKeyCode(event.keyCode);
                
                return info;
            }
            
            void CocoaWindow::InsertText(const WString& str)
            {
                NativeWindowCharInfo info{};

                NSEventModifierFlags modifierFlags = [NSEvent modifierFlags];
                info.ctrl = modifierFlags & NSEventModifierFlagControl;
                info.shift = modifierFlags & NSEventModifierFlagShift;
                info.alt = modifierFlags & NSEventModifierFlagOption;
                info.osSuper = modifierFlags & NSEventModifierFlagCommand;
                info.capslock = modifierFlags & NSEventModifierFlagCapsLock;
                
                for(int i=0; i<str.Length(); ++i)
                {
                    info.code = str[i];

                    for(int i=0; i<listeners.Count(); ++i)
                    {
                        listeners[i]->Char(info);
                    }
                }
            }
            
            void CocoaWindow::SetResizingBorder(INativeWindowListener::HitTestResult border)
            {
                resizingBorder = border;
                INativeResourceService* resourceService = cocoaController->ResourceService();
                INativeCursor* newBorderCursor = nullptr;

                switch(border)
                {
                    case INativeWindowListener::BorderLeft:
                    case INativeWindowListener::BorderRight:
                        newBorderCursor = resourceService->GetSystemCursor(INativeCursor::SizeWE);
                        break;
                        
                    case INativeWindowListener::BorderTop:
                    case INativeWindowListener::BorderBottom:
                        newBorderCursor = resourceService->GetSystemCursor(INativeCursor::SizeNS);
                        break;
                        
                    case INativeWindowListener::BorderLeftTop:
                    case INativeWindowListener::BorderRightBottom:
                        newBorderCursor = resourceService->GetSystemCursor(INativeCursor::SizeNWSE);
                        break;
                        
                    case INativeWindowListener::BorderRightTop:
                    case INativeWindowListener::BorderLeftBottom:
                        newBorderCursor = resourceService->GetSystemCursor(INativeCursor::SizeNESW);
                        break;
                        
                    default:
                        break;
                }

                if (newBorderCursor)
                {
                    // Apply border resize cursor without updating currentCursor.
                    // In hosted mode, currentCursor is managed by GuiGraphicsHost via
                    // GuiHostedWindow; polluting it here causes a desync where the
                    // hosted window's early-return optimization prevents the cursor
                    // from being restored when the mouse leaves the border area.
                    borderOverrideCursor = newBorderCursor;
                    dynamic_cast<CocoaCursor*>(newBorderCursor)->Set();
                    [nsWindow invalidateCursorRectsForView:nsWindow.contentView];
                }
                else if (borderOverrideCursor)
                {
                    // Leaving a border area: clear the override and restore
                    // the application-managed cursor.
                    borderOverrideCursor = nullptr;
                    if (currentCursor)
                    {
                        dynamic_cast<CocoaCursor*>(currentCursor)->Set();
                    }
                    [nsWindow invalidateCursorRectsForView:nsWindow.contentView];
                }
            }
            
            void CocoaWindow::HitTestMouseDown(NativeCoordinate x, NativeCoordinate y)
            {
                NativePoint p(x, y);
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    INativeWindowListener::HitTestResult r = listeners[i]->HitTest(p);
                    
                    switch(r)
                    {
                        case INativeWindowListener::BorderLeft:
                        case INativeWindowListener::BorderRight:
                        case INativeWindowListener::BorderTop:
                        case INativeWindowListener::BorderBottom:
                        case INativeWindowListener::BorderLeftTop:
                        case INativeWindowListener::BorderRightTop:
                        case INativeWindowListener::BorderLeftBottom:
                        case INativeWindowListener::BorderRightBottom:
                            resizing = true;
                            lastBorder = GetBounds();
                            return;
                            
                        case INativeWindowListener::Title:
                            lastBorder = GetBounds();
                            moving = true;
                            return;
                            
                        default:
                            break;
                    }
                }
            }
            
            void CocoaWindow::HitTestMouseMove(NativeCoordinate x, NativeCoordinate y)
            {
                NativePoint p(x, y);
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    INativeWindowListener::HitTestResult r = listeners[i]->HitTest(p);
                    
                    switch(r)
                    {
                        case INativeWindowListener::BorderLeft:
                        case INativeWindowListener::BorderRight:
                        case INativeWindowListener::BorderTop:
                        case INativeWindowListener::BorderBottom:
                        case INativeWindowListener::BorderLeftTop:
                        case INativeWindowListener::BorderRightTop:
                        case INativeWindowListener::BorderLeftBottom:
                        case INativeWindowListener::BorderRightBottom:
                        case INativeWindowListener::Title:
                            SetResizingBorder(r);
                            return;
                            
                        default:
                            SetResizingBorder(INativeWindowListener::NoDecision);
                            break;
                    }
                }
            }
            
            void CocoaWindow::HitTestMouseUp(NativeCoordinate x, NativeCoordinate y)
            {
                if(resizing)
                {
                    resizing = false;
                    borderOverrideCursor = nullptr;
                    SetWindowCursor(cocoaController->ResourceService()->GetDefaultSystemCursor());
                }
                else if(moving)
                {
                    moving = false;
                    borderOverrideCursor = nullptr;
                    SetWindowCursor(cocoaController->ResourceService()->GetDefaultSystemCursor());
                }
                else
                {
                    NativePoint p(x, y);
                    for(vint i=0;i<listeners.Count();i++)
                    {
                        switch(listeners[i]->HitTest(p))
                        {
                            case INativeWindowListener::ButtonMinimum:
                                ShowMinimized();
                                return;
                                
                            case INativeWindowListener::ButtonMaximum:
                                if (GetSizeState() == INativeWindow::Maximized)
                                {
                                    ShowRestored();
                                }
                                else
                                {
                                    ShowMaximized();
                                }
                                return;
                                
                            case INativeWindowListener::ButtonClose:
                                Hide(true);
                                return;
                                
                            default:
                                break;
                        }
                    }
                }
            }
            
            void CocoaWindow::MovingDragged()
            {
                vint diffX = [NSEvent mouseLocation].x - mouseDownX;
                vint diffY = -([NSEvent mouseLocation].y - mouseDownY);
                
                NativeRect bounds = lastBorder;
                
                bounds.x1 += diffX;
                bounds.y1 += diffY;
                bounds.x2 += diffX;
                bounds.y2 += diffY;
                
                NSScreen* screen = GetWindowScreen(nsWindow);
                NSRect visibleFrame = screen.visibleFrame;
                visibleFrame.origin.y = screen.frame.size.height - (visibleFrame.origin.y + visibleFrame.size.height);
                
                if(bounds.x2 < visibleFrame.origin.x + 10)
                    bounds.x2 = visibleFrame.origin.x + 10;
                if(bounds.y2 < visibleFrame.origin.y + 10)
                    bounds.y2 = visibleFrame.origin.y + 10;
                
                if(bounds.x1 > visibleFrame.size.width + visibleFrame.origin.x - 10)
                    bounds.x1 = visibleFrame.size.width + visibleFrame.origin.x - 10;
                if(bounds.y1 > visibleFrame.size.height + visibleFrame.origin.y - 10)
                    bounds.y1 = visibleFrame.size.height + visibleFrame.origin.y - 10;
                
                SetBounds(bounds);
            }
            
            void CocoaWindow::ResizingDragged()
            {
                vint diffX = [NSEvent mouseLocation].x - mouseDownX;
                vint diffY = -([NSEvent mouseLocation].y - mouseDownY);
                
                NativeRect bounds = lastBorder;
                NSScreen* screen = GetWindowScreen(nsWindow);
                
#define CHECK_X1 if(bounds.x1 > bounds.x2 - 1) bounds.x1 = bounds.x2 - 1;
#define CHECK_X2 if(bounds.x2 < bounds.x1 + 1) bounds.x2 = bounds.x1 + 1;
#define CHECK_Y1 if(bounds.y1 > bounds.y2 - 1) bounds.y1 = bounds.y2 - 1;
#define CHECK_Y2 if(bounds.y2 < bounds.y1 + 1) bounds.y2 = bounds.y1 + 1;
                
                switch(resizingBorder)
                {
                    case INativeWindowListener::BorderLeft:
                        bounds.x1 += diffX;
                        
                        CHECK_X1;
                        break;
                        
                    case INativeWindowListener::BorderRight:
                        bounds.x2 += diffX;
                        
                        CHECK_X2;
                        break;
                        
                    case INativeWindowListener::BorderTop:
                        bounds.y1 += diffY;
                        
                        CHECK_Y1;
                        break;
                        
                    case INativeWindowListener::BorderBottom:
                        bounds.y2 += diffY;
                        
                        CHECK_Y2;
                        break;
                        
                    case INativeWindowListener::BorderLeftTop:
                        bounds.x1 += diffX;
                        bounds.y1 += diffY;
                        
                        CHECK_X1;
                        CHECK_Y1;
                        break;
                        
                    case INativeWindowListener::BorderRightTop:
                        bounds.x2 += diffX;
                        bounds.y1 += diffY;
                        
                        CHECK_X2;
                        CHECK_Y1;
                        break;
                        
                    case INativeWindowListener::BorderLeftBottom:
                        bounds.x1 += diffX;
                        bounds.y2 += diffY;
                        
                        CHECK_X1;
                        CHECK_Y2;
                        break;
                        
                    case INativeWindowListener::BorderRightBottom:
                        bounds.x2 += diffX;
                        bounds.y2 += diffY;
                        
                        CHECK_X2;
                        CHECK_Y2;
                        break;
                        
                    default:
                        break;
                }
                
                NSRect visibleFrame = screen.visibleFrame;
                visibleFrame.origin.y = screen.frame.size.height - (visibleFrame.origin.y + visibleFrame.size.height);
                
                if(bounds.x1 < visibleFrame.origin.x)
                    bounds.x1 = visibleFrame.origin.x;
                if(bounds.x2 > visibleFrame.size.width + visibleFrame.origin.x)
                    bounds.x2 = visibleFrame.size.width + visibleFrame.origin.x;
                if(bounds.y1 < visibleFrame.origin.y)
                    bounds.y1 = visibleFrame.origin.y;
                if(bounds.y2 > visibleFrame.size.height + visibleFrame.origin.y)
                    bounds.y2 = visibleFrame.size.height + visibleFrame.origin.y;
                
                // Let GacUI enforce minimum window size before applying the frame.
                // This matches the Windows WM_SIZING behavior where Moving() is
                // called with draggingBorder=true, allowing the framework to clamp
                // the dragged edge instead of the opposite edge bouncing back.
                for(vint i=0; i<listeners.Count(); ++i)
                {
                    listeners[i]->Moving(bounds, false, true);
                }
                
                NativeRect flipped = FlipRect(nsWindow, bounds);
                NSRect nsBounds = NSMakeRect((CGFloat)flipped.Left().value,
                                             (CGFloat)flipped.Top().value,
                                             (CGFloat)flipped.Width().value,
                                             (CGFloat)flipped.Height().value);
                [nsWindow setFrame:nsBounds  display:YES];
            }
            
            void CocoaWindow::HandleEventInternal(NSEvent* event)
            {
                // AppKit can still deliver clicks to a disabled owner that cannot become key.
                if (!enabled) return;

                switch([event type])
                {
                    case NSEventTypeLeftMouseDown:
                    case NSEventTypeRightMouseDown:
                    case NSEventTypeOtherMouseDown:
                        ClosePopups(this);
                        break;
                    default:
                        break;
                }

                switch([event type])
                {
                    case NSEventTypeCursorUpdate:
//                        SetWindowCursor(currentCursor);
                        break;
                        
                    case NSEventTypeLeftMouseDown:
                    case NSEventTypeRightMouseDown:
                    case NSEventTypeOtherMouseDown:
                    {
                        NativeMouseButton button;
                        if (!GetMouseButton(event, button))
                        {
                            break;
                        }

                        NativeWindowMouseInfo info = CreateMouseInfo(nsWindow, event);
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->MouseDown(button, info);
                        }

                        if(event.clickCount == 2)
                        {
                            for(vint i=0; i<listeners.Count(); ++i)
                            {
                                listeners[i]->MouseDoubleClick(button, info);
                            }
                        }

                        if(button == NativeMouseButton::Left)
                        {
                            mouseDownX = [NSEvent mouseLocation].x;
                            mouseDownY = [NSEvent mouseLocation].y;

                            if(customFrameMode)
                            {
                                HitTestMouseDown(info.x, info.y);
                            }
                        }
                        break;
                    }
                        
                    case NSEventTypeLeftMouseUp:
                    case NSEventTypeRightMouseUp:
                    case NSEventTypeOtherMouseUp:
                    {
                        NativeMouseButton button;
                        if (!GetMouseButton(event, button))
                        {
                            break;
                        }

                        NativeWindowMouseInfo info = CreateMouseInfo(nsWindow, event);
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->MouseUp(button, info);
                        }

                        if(button == NativeMouseButton::Left && customFrameMode)
                        {
                            HitTestMouseUp(info.x, info.y);
                        }
                        break;
                    }
                        
                    case NSEventTypeMouseMoved:
                    case NSEventTypeLeftMouseDragged:
                    case NSEventTypeRightMouseDragged:
                    case NSEventTypeOtherMouseDragged:
                    {
                        NativeWindowMouseInfo info = CreateMouseInfo(nsWindow, event);
                        info.nonClient = !mouseHoving;
                        
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->MouseMoving(info);
                        }
                        mouseLastX = info.x.value;
                        mouseLastY = info.y.value;
                        
                        if(customFrameMode)
                        {
                            if(event.type == NSEventTypeMouseMoved)
                            {
                                if(!resizing)
                                    HitTestMouseMove(mouseLastX, mouseLastY);
                            }
                            
                            if(event.type == NSEventTypeLeftMouseDragged ||
                               event.type == NSEventTypeMouseMoved)
                            {
                                if(resizing)
                                    ResizingDragged();
                                
                                if(moving)
                                    MovingDragged();
                            }
                        }
                        
                        break;
                    }
                        
                    case NSEventTypeMouseEntered:
                    {
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->MouseEntered();
                        }
                        mouseHoving = true;
                        break;
                    }
                        
                    case NSEventTypeMouseExited:
                    {
//                        NativeWindowMouseInfo info = CreateMouseInfo(nsWindow, event);
                        
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->MouseLeaved();
                        }
                        mouseHoving = false;
                        break;
                    }
                        
                    case NSEventTypeScrollWheel:
                    {
                        NativeWindowMouseInfo info = CreateMouseInfo(nsWindow, event);
                        
                        
                        if([event respondsToSelector:@selector(scrollingDeltaY)])
                        {
                            double deltaY;
                            
#if MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
                            if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_6)
                            {
                                deltaY = [event scrollingDeltaY];
                                
                                if ([event hasPreciseScrollingDeltas])
                                {
                                    deltaY *= 0.2;
                                }
                            }
                            else
#endif /*MAC_OS_X_VERSION_MAX_ALLOWED*/
                            {
                                deltaY = [event deltaY];
                            }
                            
                            info.wheel = (int)deltaY;
                            
                            for(vint i=0; i<listeners.Count(); ++i)
                            {
                                listeners[i]->VerticalWheel(info);
                            }
                            break;
                        }
                        
                        if([event respondsToSelector:@selector(scrollingDeltaX)])
                        {
                            double deltaX;
                            
#if MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
                            if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_6)
                            {
                                deltaX = [event scrollingDeltaY];
                                
                                if ([event hasPreciseScrollingDeltas])
                                {
                                    deltaX *= 0.2;
                                }
                            }
                            else
#endif /*MAC_OS_X_VERSION_MAX_ALLOWED*/
                            {
                                deltaX = [event deltaY];
                            }
                            
                            info.wheel = (int)deltaX;
                            
                            for(vint i=0; i<listeners.Count(); ++i)
                            {
                                listeners[i]->HorizontalWheel(info);
                            }
                            break;
                        }

                    }
                        
                    case NSEventTypeKeyDown:
                    {
                        NativeWindowKeyInfo info = CreateKeyInfo(nsWindow, event);
                        
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->KeyDown(info);
                        }
                        
                        NativeWindowCharInfo charInfo{};
                        if(GetCocoaInputService()->ConvertToPrintable(charInfo, event))
                        {
                            for(vint i=0; i<listeners.Count(); ++i)
                            {
                                listeners[i]->Char(charInfo);
                            }
                        }
                        break;
                    }
                        
                    case NSEventTypeKeyUp:
                    {
                        NativeWindowKeyInfo info = CreateKeyInfo(nsWindow, event);
                        
                        for(vint i=0; i<listeners.Count(); ++i)
                        {
                            listeners[i]->KeyUp(info);
                        }
                        break;
                    }
                        
                    case NSEventTypeFlagsChanged: // modifier flags
                        break;
                        
                    default:
                        break;
                }
            }
            
            void CocoaWindow::DragEntered()
            {
                
            }
            
            void CocoaWindow::PrepareDrag()
            {
                
            }
            
            void CocoaWindow::PerformFileDrag(const vl::collections::List<WString>& files)
            {
                for(vint i=0; i<draggingListeners.Count(); ++i)
                {
                    draggingListeners[i]->PerformFileDrag(files);
                }
            }
            
            void CocoaWindow::ConcludeDrag()
            {
                
            }
            
            INativeCursor* CocoaWindow::GetBorderOverrideCursor() const
            {
                return borderOverrideCursor;
            }
            
            void CocoaWindow::InstallDraggingListener(IDraggingListener* listener)
            {
                draggingListeners.Add(listener);
            }
            
            void CocoaWindow::UninstallDraggingListener(IDraggingListener* listener)
            {
                draggingListeners.Remove(listener);
            }

            void CocoaWindow::ClosePopupsOf(CocoaWindow* owner, collections::SortedList<CocoaWindow*>& exceptions)
            {
                collections::List<collections::Pair<CocoaWindow*, Ptr<bool>>> children;
                for (auto child : owner->childWindows)
                {
                    children.Add({ child, child->disposed });
                }
                for (auto [popup, popupDisposed] : children)
                {
                    if (*popupDisposed.Obj()) continue;
                    ClosePopupsOf(popup, exceptions);
                    if (!*popupDisposed.Obj() && popup->windowMode != Normal && popup->IsVisible())
                    {
                        if (!exceptions.Contains(popup))
                        {
                            popup->Hide(false);
                        }
                    }
                }
            }

            void CocoaWindow::ClosePopups(CocoaWindow* activatedWindow)
            {
                if (suppressClosePopups) return;
                collections::SortedList<CocoaWindow*> exceptions;

                if (activatedWindow)
                {
                    auto current = activatedWindow;
                    exceptions.Add(current);
                    while (auto parent = current->parentWindow)
                    {
                        current = parent;
                        exceptions.Add(parent);
                    }
                }

                ClosePopupsOnActivation(this, &exceptions);
            }

            NativeMargin CocoaWindow::GetCustomFramePadding()
            {
                if (GetSizeBox() || GetTitleBar())
                {
                    return customFramePadding;
                }
                else
                {
                    return NativeMargin(0, 0, 0, 0);
                }
            }

            void CocoaWindow::SuggestMinClientSize(NativeSize size)
            {
                [nsWindow setContentMinSize:NSMakeSize(size.x.value, size.y.value)];
            }

            Ptr<GuiImageData> CocoaWindow::GetIcon()
            {
                return Ptr<GuiImageData>();
            }

            void CocoaWindow::SetIcon(Ptr<GuiImageData> icon)
            {
            }

            Point CocoaWindow::Convert(NativePoint value)
            {
                return Point(value.x.value, value.y.value);
            }

            NativePoint CocoaWindow::Convert(Point value)
            {
                return NativePoint(value.x, value.y);
            }

            Size CocoaWindow::Convert(NativeSize value)
            {
                return Size(value.x.value, value.y.value);
            }

            NativeSize CocoaWindow::Convert(Size value)
            {
                return NativeSize(value.x, value.y);
            }

            Margin CocoaWindow::Convert(NativeMargin value)
            {
                return Margin(value.left.value, value.top.value, value.right.value, value.bottom.value);
            }

            NativeMargin CocoaWindow::Convert(Margin value)
            {
                return NativeMargin(value.left, value.top, value.right, value.bottom);
            }
        }
    }
}



@implementation CocoaNSWindow

- (BOOL)canBecomeKeyWindow
{
    // Disabled windows should not become key (matching Windows EnableWindow(FALSE) behavior)
    CocoaWindowDelegate* del = (CocoaWindowDelegate*)self.delegate;
    if (del && del.nativeWindow)
    {
        osx::CocoaWindow* cocoaWindow = dynamic_cast<osx::CocoaWindow*>(del.nativeWindow);
        if (cocoaWindow && !cocoaWindow->IsEnabled()) return NO;
    }
    if (self.parentWindow != nil)
    {
        // Borderless child windows (popups) should not become key.
        // Non-borderless child windows (modal dialogs) should become key.
        // NSWindowStyleMaskBorderless == 0, so borderless windows have styleMask == 0.
        return self.styleMask != 0;
    }
    return YES;
}

- (BOOL)canBecomeMainWindow
{
    return self.parentWindow == nil;
}


@end

@implementation CocoaWindowDelegate
{

}

- (id)initWithNativeWindow:(INativeWindow*)window
{
    if(self = [super init])
    {
        _nativeWindow = window;
        _sizeState = vl::presentation::INativeWindow::Restored;
    }
    return self;
}

- (void)reset
{

}

- (void)windowDidChangeBackingProperties:(NSNotification *)notification
{
    
}

- (void)windowDidMiniaturize:(NSNotification *)notification
{
    _sizeState = vl::presentation::INativeWindow::Minimized;
}

- (void)windowDidDeminiaturize:(NSNotification *)notification
{
    _sizeState = vl::presentation::INativeWindow::Restored;
}

- (void)windowDidEnterFullScreen:(NSNotification *)notification
{
    _sizeState = vl::presentation::INativeWindow::Maximized;
}

- (void)windowDidExitFullScreen:(NSNotification *)notification
{
    _sizeState = vl::presentation::INativeWindow::Restored;
}

- (void)windowDidMove:(NSNotification *)notification
{
    (dynamic_cast<osx::CocoaWindow*>(_nativeWindow))->InvokeMoved();
}

- (void)windowDidBecomeKey:(NSNotification *)notification
{
    (dynamic_cast<osx::CocoaWindow*>(_nativeWindow))->InvokeGotFocus();
}

- (void)windowDidResignKey:(NSNotification *)notification
{
    (dynamic_cast<osx::CocoaWindow*>(_nativeWindow))->InvokeLostFocus();
}

- (void)windowDidBecomeMain:(NSNotification *)notification
{
}

- (void)windowDidResignMain:(NSNotification *)notification
{
}

- (BOOL)windowShouldClose:(id)sender
{
    // Match Windows WM_CLOSE semantics by delegating to Hide().
    // Hide() fires BeforeClosing/AfterClosing, hides, fires Closed,
    // and triggers DestroyNativeWindow for the main window.
    // Always return NO to prevent Cocoa from releasing the NSWindow —
    // we manage the window lifecycle ourselves.
    osx::CocoaWindow* cocoaWindow = dynamic_cast<osx::CocoaWindow*>(_nativeWindow);
    cocoaWindow->Hide(true);
    return NO;
}

- (void)windowWillClose:(NSNotification *)notification
{
    // This is only reached when [nsWindow close] is called directly
    // (e.g., from the destructor cleanup). The main close logic is
    // handled in windowShouldClose: via Hide().
}

- (void)windowDidResize:(NSNotification *)notification
{
    (dynamic_cast<osx::CocoaWindow*>(_nativeWindow))->InvokeMoved();
}

@end
