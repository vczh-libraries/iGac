//
//  CocoaClipboardService.h
//  GacOSX
//
//  Created by Robert Bu on 12/9/14.
//  Copyright (c) 2014 Robert Bu. All rights reserved.
//

#ifndef __GAC_OSX_COCOA_CLIPBOARD_SERVICE_H__
#define __GAC_OSX_COCOA_CLIPBOARD_SERVICE_H__

#include "GacUI.h"
#include <chrono>

namespace vl {
    
    namespace presentation {
        
        namespace osx {

            class CocoaClipboardService;

            class CocoaClipboardReader : public Object, public INativeClipboardReader
            {
                friend class CocoaClipboardService;
            protected:
                CocoaClipboardService*		service;
            public:
                CocoaClipboardReader(CocoaClipboardService* _service);
                bool ContainsText() override;
                WString GetText() override;
                bool ContainsDocument() override;
                Ptr<DocumentModel> GetDocument() override;
                bool ContainsImage() override;
                Ptr<INativeImage> GetImage() override;
            };

            class CocoaClipboardWriter : public Object, public INativeClipboardWriter
            {
                friend class CocoaClipboardService;
            protected:
                CocoaClipboardService*		service;
                Nullable<WString>			textData;
                Ptr<DocumentModel>			documentData;
                Ptr<INativeImage>			imageData;
            public:
                CocoaClipboardWriter(CocoaClipboardService* _service);
                void SetText(const WString &value) override;
                void SetDocument(Ptr<DocumentModel> value) override;
                void SetImage(Ptr<INativeImage> value) override;
                bool Submit() override;
            };

            class CocoaClipboardService: public Object, public INativeClipboardService, public IGuiRemoteClipboardEventSource
            {
                friend class CocoaClipboardReader;
                friend class CocoaClipboardWriter;
            protected:
                INativeCallbackService*         callbackService;
                INativeImageService*            imageService;
                vint                            changeCount;
                vint                            pendingChangeCount;
                std::chrono::steady_clock::time_point pendingChangeTime;
            public:
                CocoaClipboardService(INativeCallbackService* callbacks, INativeImageService* images);
                bool                            PumpClipboardEvents() override;
                void                            CheckForUpdates(bool writeCompleted = false);
                Ptr<INativeClipboardReader>		ReadClipboard() override;
                Ptr<INativeClipboardWriter>		WriteClipboard() override;
            };

        }
    }
}

#endif
