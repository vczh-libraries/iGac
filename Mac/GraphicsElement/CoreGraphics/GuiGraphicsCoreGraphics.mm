//
//  GuiGraphicsCoreGraphics.cpp
//  GacOSX
//
//  Created by Robert Bu on 12/4/14.
//  Copyright (c) 2014 Robert Bu. All rights reserved.
//

#include "GuiGraphicsCoreGraphics.h"
#include "GuiCocoaElement.h"
#include "GuiGraphicsCoreGraphicsRenderers.h"
#include "GuiGraphicsLayoutProviderCoreText.h"

#if TARGET_OS_IOS
#include "Window.h"
using namespace vl::presentation;
#else
#include "../../NativeWindow/OSX/CocoaHelper.h"
#include "../../NativeWindow/OSX/CocoaWindow.h"
#include "../../NativeWindow/OSX/CocoaBaseView.h"
#include "../../NativeWindow/OSX/CocoaNativeController.h"

#import <Cocoa/Cocoa.h>
#import <GacUI.h>

using namespace vl::presentation;
using namespace vl::presentation::osx;

@interface CoreGraphicsView: CocoaBaseView

@property (readonly) CGLayer* drawingLayer;
@property (nonatomic, assign) bool needRepaint;

- (id)initWithCocoaWindow:(CocoaWindow*)cocoaWindow;

- (CGContextRef)getLayerContext;

- (void)resize:(CGSize)size;

@end

inline CGContextRef GetCurrentCGContext()
{
    return [[NSGraphicsContext currentContext] CGContext];
}

@implementation CoreGraphicsView
{
    CGContextRef _context;
}

- (id)initWithCocoaWindow:(CocoaWindow *)window
{
    if(self = [super initWithCocoaWindow:window])
    {
        [self resize:[self frame].size];
    }
    
    return self;
}

- (id)init
{
    assert(false);
    return nil;
}

- (void)dealloc
{
    if(_drawingLayer)
        CGLayerRelease(_drawingLayer);
    
    if(_context)
        CGContextRelease(_context);
    
    [super dealloc];
}

- (void)viewDidChangeBackingProperties
{
    [self resize:self.frame.size];
}

- (void)resize:(CGSize)size
{
    size.width = MAX(1, size.width * [[self window] backingScaleFactor]);
    size.height = MAX(1, size.height * [[self window] backingScaleFactor]);
    if (_context)
        CGContextRelease(_context);

    if (_drawingLayer)
        CGLayerRelease(_drawingLayer);

    _context = CGBitmapContextCreate(0, size.width, size.height, 8, 0, CGColorSpaceCreateDeviceRGB(), kCGImageAlphaPremultipliedLast);
    if (_context)
    {
        _drawingLayer = CGLayerCreateWithContext(_context, size, NULL);
        assert(_drawingLayer);
        _needRepaint = true;
    }
}

- (void)drawRect:(NSRect)dirtyRect
{
    if (_needRepaint)
    {
        GetOSXNativeController()->CallbackService()->Invoker()->InvokeGlobalTimer();
        _needRepaint = false;
    }

    CGContextRef context = GetCurrentCGContext();
    // window already has scaling factor, don't scale twice
    CGContextDrawLayerInRect(context, self.frame, _drawingLayer);
}

- (CGContextRef)getLayerContext
{
    return CGLayerGetContext(_drawingLayer);
}

- (CGRect)backbufferSize
{
    return CGRectMake(0, 0, self.frame.size.width * [[self window] backingScaleFactor], self.frame.size.height * [[self window] backingScaleFactor]);
}

@end
#endif

namespace vl {
    
    namespace presentation {
        
        namespace elements {
            
            GuiCoreGraphicsElement::GuiCoreGraphicsElement()
            {
                
            }
            
            GuiCoreGraphicsElement::~GuiCoreGraphicsElement()
            {
                
            }
            
        }
        
        namespace elements_coregraphics {
            
#if TARGET_OS_IOS
            using namespace ios;
#else
            using namespace osx;
#endif
            using namespace collections;
            
            class CachedCoreTextFontPackageAllocator : public GuiCachedResourceAllocatorBase<CachedCoreTextFontPackageAllocator, FontProperties, Ptr<CoreTextFontPackage>>
            {
            public:
                
#if !TARGET_OS_IOS
                ~CachedCoreTextFontPackageAllocator()
                {
                    for(vint i=0;i<deadResources.Count();i++)
                    {
                        deadResources[i].value->Release();
                    }
                    for(vint i=0;i<aliveResources.Count();i++)
                    {
                        aliveResources.Values()[i].resource->Release();
                    }
                }
#endif
                
                static Ptr<CoreTextFontPackage> CreateCoreTextFontPackage(const FontProperties& font)
                {                    
                    auto coreTextFont = Ptr(new CoreTextFontPackage);
                    
                    coreTextFont->font = CreateFontWithGacFont(font);
                    
                    if(!coreTextFont->font)
                    {
                        throw FontNotFoundException(L"Font " + font.fontFamily + L" cannot be found.");
                    }
                    
                    coreTextFont->attributes = [NSMutableDictionary dictionaryWithDictionary:@{ NSFontAttributeName: coreTextFont->font }];
                    
                    if(font.underline)
                    {
                        [coreTextFont->attributes setObject:[NSNumber numberWithInt:NSUnderlineStyleSingle] forKey:NSUnderlineStyleAttributeName];
                    }
                    
                    
                    if(font.strikeline)
                    {
                        [coreTextFont->attributes setObject:[NSNumber numberWithInt:NSUnderlineStyleSingle] forKey:NSStrikethroughStyleAttributeName];
                    }
                    
#if !TARGET_OS_IOS
                    coreTextFont->Retain();
#endif
                    
                    return coreTextFont;
                }
                
                Ptr<CoreTextFontPackage> CreateInternal(const FontProperties& font)
                {
                    return CreateCoreTextFontPackage(font);
                }
            };
            
#if TARGET_OS_IOS
            // The hosted controller creates exactly one native window.
            class CoreGraphicsObjectProvider : public ICoreGrpahicsObjectProvider
            {
                ICoreGraphicsRenderTarget* target = nullptr;
            public:
                void RecreateRenderTarget(INativeWindow*) override {}
                ICoreGraphicsRenderTarget* GetNativeCoreGraphicsRenderTarget(INativeWindow*) override { return target; }
                ICoreGraphicsRenderTarget* GetBindedRenderTarget(INativeWindow*) override { return target; }
                void SetBindedRenderTarget(INativeWindow*, ICoreGraphicsRenderTarget* value) override { target = value; }
            };
#else
            CoreGraphicsView*   GetCoreGraphicsView(INativeWindow* window);
            void                RecreateCoreGraphicsLayer(INativeWindow* window);
            
            class CoreGraphicsObjectProvider: public ICoreGrpahicsObjectProvider
            {

                void RecreateRenderTarget(INativeWindow* window)
                {
                    // todo
                }

                ICoreGraphicsRenderTarget* GetNativeCoreGraphicsRenderTarget(INativeWindow* window)
                {
                    CocoaWindow* cocoaWindow = dynamic_cast<CocoaWindow*>(window);
                    if(cocoaWindow)
                        return dynamic_cast<ICoreGraphicsRenderTarget*>(cocoaWindow->GetGraphicsHandler());
                    return 0;
                }
                
                ICoreGraphicsRenderTarget* GetBindedRenderTarget(INativeWindow* window)
                {
                    CocoaWindow* cocoaWindow = dynamic_cast<CocoaWindow*>(window);
                    if(cocoaWindow)
                        return dynamic_cast<ICoreGraphicsRenderTarget*>(cocoaWindow->GetGraphicsHandler());
                    return 0;
                }
                
                void SetBindedRenderTarget(INativeWindow* window, ICoreGraphicsRenderTarget* renderTarget)
                {
                    CocoaWindow* cocoaWindow = dynamic_cast<CocoaWindow*>(window);
                    if(cocoaWindow)
                        cocoaWindow->SetGraphicsHandler(renderTarget);
                }
                
            };

            class CoreGraphicsCocoaNativeWindowListener: public Object, public INativeWindowListener
            {
            protected:
                CoreGraphicsView*       nativeView;
                NativeSize              previousSize;
                INativeWindow*          window;
                bool					rendering = false;
                bool					movedWhileRendering = false;

            public:
                CoreGraphicsCocoaNativeWindowListener(INativeWindow* _window):
                        window(_window)
                {
                    nativeView = [[CoreGraphicsView alloc] initWithCocoaWindow:dynamic_cast<CocoaWindow*>(_window)];
                }

                void RebuildLayer(NativeSize size)
                {
                    if (previousSize != size)
                    {
                        [nativeView resize:CGSizeMake(size.x.value, size.y.value)];
                        previousSize = size;
                    }
                }

                void ResizeRenderTarget()
                {
                    RebuildLayer(window->GetClientSize());
                }

                void StartRendering()
                {
                    rendering = true;
                }

                void StopRendering()
                {
                    rendering = false;
                }

                bool RetrieveAndResetMovedWhileRendering()
                {
                    bool result = movedWhileRendering;
                    movedWhileRendering = false;
                    return result;
                }

                void Moved()
                {
                    if (rendering)
                    {
                        movedWhileRendering = true;
                    }
                    else
                    {
                        RebuildLayer(window->GetClientSize());
                    }
                }

                CoreGraphicsView* GetCoreGraphicsView() const
                {
                    return nativeView;
                }

                void RecreateRenderTarget()
                {
                    RebuildLayer(window->GetClientSize());
                }

            };

            class CoreGraphicsCocoaNativeControllerListener: public Object, public INativeControllerListener
            {
            public:
                Dictionary<INativeWindow*, Ptr<CoreGraphicsCocoaNativeWindowListener>>  nativeWindowListeners;

                void NativeWindowCreated(INativeWindow* window) override
                {
                    auto listener = Ptr(new CoreGraphicsCocoaNativeWindowListener(window));
                    window->InstallListener(listener.Obj());
                    nativeWindowListeners.Add(window, listener);
                }

                void NativeWindowDestroying(INativeWindow* window) override
                {
                    auto listener = Ptr(nativeWindowListeners[window]);
                    nativeWindowListeners.Remove(window);
                    window->UninstallListener(listener.Obj());
                }
            };

            namespace
            {
                CoreGraphicsCocoaNativeControllerListener* g_cocoaListener;
            }

            CoreGraphicsCocoaNativeWindowListener* GetNativeWindowListener(INativeWindow* window)
            {
                vint index = g_cocoaListener->nativeWindowListeners.Keys().IndexOf(window);
                return index == -1 ? 0 : g_cocoaListener->nativeWindowListeners.Values().Get(index).Obj();
            }

            CoreGraphicsView* GetCoreGraphicsView(INativeWindow* window)
            {
                vint index = g_cocoaListener->nativeWindowListeners.Keys().IndexOf(window);
                return index == -1 ? 0 : g_cocoaListener->nativeWindowListeners.Values().Get(index)->GetCoreGraphicsView();
            }

            void RecreateCoreGraphicsLayer(INativeWindow* window)
            {
                vint index = g_cocoaListener->nativeWindowListeners.Keys().IndexOf(window);
                if (index == -1)
                {
                    g_cocoaListener->nativeWindowListeners.Values().Get(index)->RecreateRenderTarget();
                }
            }
#endif
            
            namespace
            {
                ICoreGrpahicsObjectProvider* g_coreGraphicsObjectProvider;
            }
            
            ICoreGrpahicsObjectProvider* GetCoreGraphicsObjectProvider()
            {
                return g_coreGraphicsObjectProvider;
            }
            
            void SetCoreGraphicsObjectProvider(ICoreGrpahicsObjectProvider* provider)
            {
                g_coreGraphicsObjectProvider = provider;
            }

            class CoreGraphicsRenderTarget: public ICoreGraphicsRenderTarget
            {
#if TARGET_OS_IOS
                ios::Window* window;
                CGContextRef context = nullptr;
            public:
                explicit CoreGraphicsRenderTarget(INativeWindow* native)
                    : window(dynamic_cast<ios::Window*>(native)) {}

                void StartRenderingOnNativeWindow() override
                {
                    context = window->BeginFrame();
                    SetCurrentRenderTarget(this);
                }

                RenderTargetFailure StopRenderingOnNativeWindow() override
                {
                    SetCurrentRenderTarget(nullptr);
                    window->EndFrame();
                    context = nullptr;
                    return RenderTargetFailure::None;
                }

                CGContextRef GetCGContext() const override { return context; }
#else
            protected:
                CoreGraphicsView*       nativeView;
                INativeWindow*          window;
                
            public:
                CoreGraphicsRenderTarget(INativeWindow* _window):
                    nativeView(0),
                    window(_window)
                {
                    nativeView = GetCoreGraphicsView(window);
                    
                    [GetNativeWindow(window) setContentView:nativeView];
                }
                
                ~CoreGraphicsRenderTarget()
                {
                    //[[nativeView window] setContentView:nil];
                }

                void StartRenderingOnNativeWindow() override
                {
                    auto listener = GetNativeWindowListener(window);
                    listener->StartRendering();

                    CGContextRef context = (CGContextRef)GetCGContext();
                    if(!context)
                        return;

                    SetCurrentRenderTarget(this);
                    [NSGraphicsContext saveGraphicsState];
                    [NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithCGContext:context
                                                                                                 flipped:true]];
                    CGContextSetFillColorWithColor(context, [NSColor blackColor].CGColor);
                    CGContextFillRect(context, [nativeView backbufferSize]);
                    CGContextSaveGState(context);
                    // flip the context and scaling for retina display, since gac's origin is upper-left (0, 0)
                    CGContextTranslateCTM(context, 0, nativeView.frame.size.height * nativeView.window.backingScaleFactor);
                    CGContextScaleCTM(context, 1.0f * nativeView.window.backingScaleFactor, -1.0f * nativeView.window.backingScaleFactor);
                }

				RenderTargetFailure StopRenderingOnNativeWindow() override
                {
                    auto listener = GetNativeWindowListener(window);
                    listener->StopRendering();
                    bool moved = listener->RetrieveAndResetMovedWhileRendering();

                    CGContextRef context = (CGContextRef)GetCGContext();
                    if (context) {
                        CGContextRestoreGState(context);
                        [NSGraphicsContext restoreGraphicsState];
                        SetCurrentRenderTarget(0);
                        return !moved ? RenderTargetFailure::None : RenderTargetFailure::ResizeWhileRendering;;
                    }
                    return RenderTargetFailure::LostDevice;
                }

#endif

				Size GetCanvasSize() override
                {
                    return window->Convert(window->GetClientSize());
                }

				void AfterPushedClipper(Rect clipper, Rect validArea, reflection::DescriptableObject* generator) override
				{
                    CGContextRef context = (CGContextRef)GetCGContext();
                    CGContextSaveGState((CGContextRef)GetCGContext());
                    CGRect rect = CGRectMake(validArea.Left(), validArea.Top(), validArea.Width(), validArea.Height());
                    CGContextClipToRect(context, rect);
				}

				void AfterPushedClipperAndBecameInvalid(Rect clipper, reflection::DescriptableObject* generator) override
				{
				}

				void AfterPoppedClipperAndBecameValid(Rect validArea, bool clipperExists, reflection::DescriptableObject* generator) override
				{
				}

				void AfterPoppedClipper(Rect validArea, bool clipperExists, reflection::DescriptableObject* generator) override
				{
                    CGContextRestoreGState((CGContextRef)GetCGContext());
				}
                
#if !TARGET_OS_IOS
                CGContextRef GetCGContext() const override
                {
                    return [nativeView getLayerContext];
                }
#endif
            };
            
            class CoreGraphicsResourceManager: public GuiGraphicsResourceManager, public INativeControllerListener, public ICoreGraphicsResourceManager
            {
            protected:
                SortedList<Ptr<CoreGraphicsRenderTarget>>   renderTargets;
                
                CachedCoreTextFontPackageAllocator          coreTextFonts;
                
                Ptr<CoreTextLayoutProvider>                 layoutProvider;
                
            public:
                CoreGraphicsResourceManager()
                {
                    g_coreGraphicsObjectProvider = new CoreGraphicsObjectProvider;
                    
                    layoutProvider = Ptr(new CoreTextLayoutProvider);
                }
                
                IGuiGraphicsRenderTarget* GetRenderTarget(INativeWindow* window) override
                {
                    return GetCoreGraphicsObjectProvider()->GetBindedRenderTarget(window);
                }
                
                void RecreateRenderTarget(INativeWindow* window) override
                {
                    NativeWindowDestroying(window);
                    GetCoreGraphicsObjectProvider()->RecreateRenderTarget(window);
                    NativeWindowCreated(window);
                }
                
                IGuiGraphicsLayoutProvider* GetLayoutProvider() override
                {
                    return layoutProvider.Obj();
                }
                
                void NativeWindowCreated(INativeWindow* window) override
                {
                    auto renderTarget = Ptr(new CoreGraphicsRenderTarget(window));
                    renderTargets.Add(renderTarget);
                    GetCoreGraphicsObjectProvider()->SetBindedRenderTarget(window, renderTarget.Obj());
                }
                
                void NativeWindowDestroying(INativeWindow* window) override
                {
                    auto renderTarget = dynamic_cast<CoreGraphicsRenderTarget*>(GetCoreGraphicsObjectProvider()->GetBindedRenderTarget(window));
                    renderTargets.Remove(renderTarget);
                    GetCoreGraphicsObjectProvider()->SetBindedRenderTarget(window, 0);
                }

                void ResizeRenderTarget(INativeWindow* window) override
                {
#if !TARGET_OS_IOS
                    if (auto listener = GetNativeWindowListener(window))
                    {
                        return listener->ResizeRenderTarget();
                    }
#endif
                }
                
                Ptr<CoreTextFontPackage> CreateCoreTextFont(const FontProperties& font) override
                {
                    return coreTextFonts.Create(font);
                }
                
                void DestroyCoreTextFont(const FontProperties& font) override
                {
                    coreTextFonts.Destroy(font);
                }

                Ptr<IGuiGraphicsElement> CreateRawElement() override
                {
                    return Ptr(GuiCocoaElement::Create());
                }
            };
            
            namespace {
                
                ICoreGraphicsRenderTarget*      g_currentRenderTarget;
                ICoreGraphicsResourceManager*   g_coreGraphicsResourceManager;
                
            }
            
            void SetCurrentRenderTarget(ICoreGraphicsRenderTarget* renderTarget)
            {
                g_currentRenderTarget = renderTarget;
            }
            
            ICoreGraphicsRenderTarget* GetCurrentRenderTarget()
            {
                return g_currentRenderTarget;
            }
            
            ICoreGraphicsResourceManager* GetCoreGraphicsResourceManager()
            {
                return g_coreGraphicsResourceManager;
            }
            
            void SetCoreGraphicsResourceManager(ICoreGraphicsResourceManager* rm)
            {
                g_coreGraphicsResourceManager = rm;
            }
        }
    }
    
}

#if !TARGET_OS_IOS
using namespace vl::presentation::osx;
#endif
using namespace vl::presentation::elements_coregraphics;

extern void GuiRawMain();
extern void GuiApplicationMain();

void CoreGraphicsMain(INativeController* nativeController, GuiHostedController* hostedController, bool raw)
{
#if !TARGET_OS_IOS
    // Listeners must be installed on the native controller's callback service,
    // not the hosted controller's. In hosted mode, GuiHostedController fires
    // NativeWindowCreated for virtual GuiHostedWindow objects, which are not
    // real CocoaWindows and cannot be used to create CoreGraphicsRenderTargets.
    g_cocoaListener = new CoreGraphicsCocoaNativeControllerListener();
    nativeController->CallbackService()->InstallListener(g_cocoaListener);
#endif
    
    CoreGraphicsResourceManager resourceManager;
    SetCoreGraphicsResourceManager(&resourceManager);
    nativeController->CallbackService()->InstallListener(&resourceManager);
    
    // Wrap resource manager for hosted mode
    elements::GuiHostedGraphicsResourceManager* hostedResourceManager = nullptr;
    if (hostedController)
    {
        hostedResourceManager = new elements::GuiHostedGraphicsResourceManager(hostedController, &resourceManager);
        SetGuiGraphicsResourceManager(hostedResourceManager);
    }
    else
    {
        SetGuiGraphicsResourceManager(&resourceManager);
    }
    
    elements_coregraphics::GuiSolidBorderElementRenderer::Register();
    elements_coregraphics::Gui3DBorderElementRenderer::Register();
    elements_coregraphics::Gui3DSplitterElementRenderer::Register();
    elements_coregraphics::GuiSolidBackgroundElementRenderer::Register();
    elements_coregraphics::GuiGradientBackgroundElementRenderer::Register();
    elements_coregraphics::GuiSolidLabelElementRenderer::Register();
    elements_coregraphics::GuiImageFrameElementRenderer::Register();
    elements_coregraphics::GuiPolygonElementRenderer::Register();
    elements_coregraphics::GuiCoreGraphicsElementRenderer::Register();
    elements_coregraphics::GuiCocoaElementRenderer::Register();
    elements_coregraphics::GuiInnerShadowElementRenderer::Register();
    elements_coregraphics::GuiFocusRectangleElementRenderer::Register();
    elements::GuiDocumentElementRenderer::Register();

    if (hostedController) hostedController->Initialize();
    
    {
        if (raw)
        {
            GuiRawMain();
        }
        else
        {
            GuiApplicationMain();
        }
    }

    if (hostedController) hostedController->Finalize();
    
    SetGuiGraphicsResourceManager(nullptr);
    if (hostedResourceManager) delete hostedResourceManager;
    
#if TARGET_OS_IOS
    nativeController->CallbackService()->UninstallListener(&resourceManager);
    SetCoreGraphicsResourceManager(nullptr);
    delete g_coreGraphicsObjectProvider;
    SetCoreGraphicsObjectProvider(nullptr);
#else
    nativeController->CallbackService()->UninstallListener(g_cocoaListener);
    delete g_cocoaListener;
#endif

}
