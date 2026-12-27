#pragma once
#include "AppleGraphics.h"

namespace vl::presentation::ios
{
    class ClipboardReader final : public Object, public INativeClipboardReader
    {
    public:
        bool ContainsText() override { return UIPasteboard.generalPasteboard.hasStrings; }
        WString GetText() override { return ToGacString(UIPasteboard.generalPasteboard.string); }
        bool ContainsDocument() override { return false; }
        Ptr<DocumentModel> GetDocument() override { return nullptr; }
        bool ContainsImage() override { return false; }
        Ptr<INativeImage> GetImage() override { return nullptr; }
    };

    class ClipboardWriter final : public Object, public INativeClipboardWriter
    {
        NSString* text = nil;
    public:
        void SetText(const WString& value) override { text = WStringToNSString(value); }
        void SetDocument(Ptr<DocumentModel> value) override
        {
            if (!text) SetText(value->GetTextForReading(L"\r\n"));
        }
        void SetImage(Ptr<INativeImage>) override { CHECK_FAIL(L"Copying images is unsupported on iOS."); }
        bool Submit() override
        {
            if (!text) return false;
            auto board = UIPasteboard.generalPasteboard;
            auto previous = board.changeCount;
            [board setItems:@[@{@"public.utf8-plain-text": text}] options:@{UIPasteboardOptionLocalOnly: @YES}];
            return board.changeCount != previous;
        }
    };
}
