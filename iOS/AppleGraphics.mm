#include "AppleGraphics.h"

namespace vl::presentation::ios
{
    NSString* WStringToNSString(const WString& text)
    {
        return [[NSString alloc] initWithBytes:text.Buffer() length:text.Length() * sizeof(wchar_t)
                                      encoding:NSUTF32LittleEndianStringEncoding];
    }

    WString ToGacString(NSString* text)
    {
        auto bytes = [text dataUsingEncoding:NSUTF32LittleEndianStringEncoding];
        return WString::CopyFrom((const wchar_t*)bytes.bytes, bytes.length / sizeof(wchar_t));
    }

    UIFont* CreateFontWithFontFamily(NSString* family, UIFontDescriptorSymbolicTraits traits, CGFloat size)
    {
        UIFont* font = [UIFont systemFontOfSize:size];
        if (family.length && ![family hasPrefix:@"."])
            font = [UIFont fontWithName:family size:size] ?: font;
        UIFontDescriptor* descriptor = [font.fontDescriptor fontDescriptorWithSymbolicTraits:traits];
        return descriptor ? [UIFont fontWithDescriptor:descriptor size:size] : font;
    }

    UIFont* CreateFontWithGacFont(const FontProperties& font)
    {
        UIFontDescriptorSymbolicTraits traits = 0;
        if (font.bold) traits |= UIFontDescriptorTraitBold;
        if (font.italic) traits |= UIFontDescriptorTraitItalic;
        return CreateFontWithFontFamily(WStringToNSString(font.fontFamily), traits, font.size);
    }

    class Image : public Object, public INativeImage
    {
        INativeImageService* service;
        ImageFrame frame;
        FormatType format;
    public:
        Image(INativeImageService* service, UIImage* image, FormatType format)
            : service(service), frame(this, image), format(format) {}
        INativeImageService* GetImageService() override { return service; }
        FormatType GetFormat() override { return format; }
        vint GetFrameCount() override { return 1; }
        INativeImageFrame* GetFrame(vint index) override { return index == 0 ? &frame : nullptr; }
        void SaveToStream(stream::IStream&, FormatType) override
        {
            CHECK_FAIL(L"Image encoding is unsupported on iOS.");
        }
    };

    Ptr<INativeImage> ImageService::CreateImageFromFile(const WString& path)
    {
        NSData* data = [NSData dataWithContentsOfFile:WStringToNSString(path)];
        return CreateImageFromMemory((void*)data.bytes, data.length);
    }

    Ptr<INativeImage> ImageService::CreateImageFromMemory(void* bytes, vint length)
    {
        if (!bytes || length <= 0) return nullptr;
        auto image = [UIImage imageWithData:[NSData dataWithBytes:bytes length:length]];
        if (!image.CGImage) return nullptr;
        using Format = INativeImage::FormatType;
        auto format = Format::Unknown;
        if (length >= 8 && !memcmp(bytes, "\x89PNG\r\n\x1a\n", 8)) format = Format::Png;
        if (length >= 3 && !memcmp(bytes, "\xff\xd8\xff", 3)) format = Format::Jpeg;
        return Ptr(new Image(this, image, format));
    }

    Ptr<INativeImage> ImageService::CreateImageFromStream(stream::IStream& input)
    {
        NSMutableData* data = [NSMutableData data];
        char buffer[8192];
        while (auto count = input.Read(buffer, sizeof(buffer)))
        {
            CHECK_ERROR(count > 0, L"Image stream read failed.");
            [data appendBytes:buffer length:count];
        }
        return CreateImageFromMemory(data.mutableBytes, data.length);
    }
}
