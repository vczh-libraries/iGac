#pragma once

#include "GuiGraphicsCoreGraphics.h"
#import <UIKit/UIKit.h>

namespace vl::presentation::ios
{
    NSString* WStringToNSString(const WString& text);
    WString ToGacString(NSString* text);
    UIFont* CreateFontWithFontFamily(NSString* family, UIFontDescriptorSymbolicTraits traits, CGFloat size);
    UIFont* CreateFontWithGacFont(const FontProperties& font);
    INativeController* GetIOSController();

    class ImageFrame : public NativeImageFrameBase
    {
        INativeImage* owner;
        UIImage* image;
    public:
        ImageFrame(INativeImage* owner, UIImage* image) : owner(owner), image(image) {}
        INativeImage* GetImage() override { return owner; }
        CGImageRef GetCGImage() { return image.CGImage; }
        Size GetSize() override { return Size(CGImageGetWidth(GetCGImage()), CGImageGetHeight(GetCGImage())); }
    };

    class ImageService : public Object, public INativeImageService
    {
    public:
        Ptr<INativeImage> CreateImageFromFile(const WString& path) override;
        Ptr<INativeImage> CreateImageFromMemory(void* bytes, vint length) override;
        Ptr<INativeImage> CreateImageFromStream(stream::IStream& input) override;
    };
}
