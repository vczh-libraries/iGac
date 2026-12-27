#include "Window.h"

using namespace vl;
using namespace vl::presentation;
using namespace vl::presentation::controls;
using namespace vl::presentation::ios;

namespace
{
    GuiControl* FocusedBox()
    {
        for (auto window : GetApplication()->GetWindows())
        {
            if (!window->GetFocused()) continue;
            auto focus = window->GetGraphicsHost()->GetFocusedComposition();
            if (!focus) continue;
            auto control = focus->GetRelatedControl();
            if (dynamic_cast<GuiSinglelineTextBox*>(control) || dynamic_cast<GuiMultilineTextBox*>(control))
            {
                auto document = dynamic_cast<GuiDocumentCommonInterface*>(control);
                if (control->GetVisuallyEnabled() && control->GetVisible() &&
                    document->GetEditMode() == GuiDocumentEditMode::Editable) return control;
            }
        }
        return nullptr;
    }

    // UIKit uses UTF-16 offsets. Each GacUI column is one wchar_t scalar.
    TextPos Position(const WString& text, vint index)
    {
        TextPos pos;
        for (vint i = 0; i < index; i++)
        {
            if (text[i] == L'\n') pos = TextPos(pos.row + 1, 0);
            else pos.column++;
        }
        return pos;
    }

    NSUInteger Offset(const WString& text, TextPos pos)
    {
        NSUInteger offset = 0;
        for (vint i = 0; i < text.Length() && (pos.row || pos.column); i++)
        {
            if (text[i] == L'\n') pos.row--;
            else if (!pos.row) pos.column--;
            offset += text[i] > 0xFFFF ? 2 : 1;
        }
        return offset;
    }
}

// One responder per focus lifetime. Late input callbacks cannot target another box.
@interface GacEditor : UITextView <UITextViewDelegate>
{
    __weak GacView* content;
    GuiControl* box;
    GuiDocumentCommonInterface* document;
    vl::Ptr<GuiDisposedFlag> lifetime;
    BOOL marking;
}
- (instancetype)initWithBox:(GuiControl*)control inView:(GacView*)view;
- (GuiControl*)owner;
- (void)commit;
@end

@implementation GacEditor
- (GuiControl*)owner
{
    return content.editor == self && !lifetime->IsDisposed() ? box : nullptr;
}

- (instancetype)initWithBox:(GuiControl*)control inView:(GacView*)view
{
    self = [super initWithFrame:CGRectZero textContainer:nil];
    if (self)
    {
        content = view;
        box = control;
        lifetime = box->GetDisposedFlag();
        document = dynamic_cast<GuiDocumentCommonInterface*>(box);
        self.font = CreateFontWithGacFont(box->GetDisplayFont());
        self.backgroundColor = UIColor.secondarySystemBackgroundColor;
        self.textColor = UIColor.labelColor;
        if (auto line = dynamic_cast<GuiSinglelineTextBox*>(box))
        {
            self.returnKeyType = UIReturnKeyDone;
            self.textContainer.maximumNumberOfLines = 1;
            self.textContainer.widthTracksTextView = NO;
            self.textContainer.size = CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX);
            if (line->GetPasswordChar())
            {
                self.secureTextEntry = YES;
                self.textContentType = UITextContentTypePassword;
                self.autocorrectionType = UITextAutocorrectionTypeNo;
                self.autocapitalizationType = UITextAutocapitalizationTypeNone;
                self.spellCheckingType = UITextSpellCheckingTypeNo;
                self.smartQuotesType = UITextSmartQuotesTypeNo;
                self.smartDashesType = UITextSmartDashesTypeNo;
                self.smartInsertDeleteType = UITextSmartInsertDeleteTypeNo;
                self.inlinePredictionType = UITextInlinePredictionTypeNo;
                if (@available(iOS 18.0, *)) self.writingToolsBehavior = UIWritingToolsBehaviorNone;
            }
        }
        [self loadDocument];
    }
    return self;
}

- (void)loadDocument
{
    // Assigning text resets UIKit's selection and can synchronously notify the delegate.
    self.delegate = nil;
    auto text = document->GetDocument()->GetTextForReading(L"\n");
    self.text = WStringToNSString(text);
    auto a = Offset(text, document->GetCaretBegin());
    auto b = Offset(text, document->GetCaretEnd());
    self.selectedRange = NSMakeRange(MIN(a, b), MAX(a, b) - MIN(a, b));
    self.delegate = self;
}

- (void)commit
{
    if (![self owner] || marking || self.markedTextRange) return;
    auto before = document->GetDocument()->GetTextForReading(L"\n");
    auto after = ToGacString(self.text);
    if (before != after)
    {
        // UIKit can replace a range unrelated to the current caret (autocorrection).
        vint start = 0, oldEnd = before.Length(), newEnd = after.Length();
        while (start < oldEnd && start < newEnd && before[start] == after[start]) start++;
        while (oldEnd > start && newEnd > start && before[oldEnd - 1] == after[newEnd - 1])
        {
            oldEnd--;
            newEnd--;
        }
        auto replacement = WStringToNSString(after.Sub(start, newEnd - start));
        auto lines = [replacement componentsSeparatedByString:@"\n"];
        collections::Array<WString> paragraphs(lines.count);
        for (NSUInteger i = 0; i < lines.count; i++) paragraphs[i] = ToGacString(lines[i]);
        document->EditText(Position(before, start), Position(before, oldEnd), true, paragraphs);
        if (![self owner]) return;
    }
    auto range = self.selectedRange;
    if (range.location == NSNotFound) return;
    auto begin = Position(after, ToGacString([self.text substringToIndex:range.location]).Length());
    auto end = Position(after, ToGacString([self.text substringToIndex:NSMaxRange(range)]).Length());
    if (document->GetCaretBegin() != begin || document->GetCaretEnd() != end) document->SetCaret(begin, end);
}

- (void)setMarkedText:(NSString*)text selectedRange:(NSRange)range
{
    marking = YES;
    [super setMarkedText:text selectedRange:range];
    marking = NO;
}

- (void)unmarkText
{
    [super unmarkText];
    [self commit];
}

- (void)textViewDidChange:(UITextView*)textView
{
    [self commit];
}

- (void)textViewDidChangeSelection:(UITextView*)textView
{
    [self commit];
}

- (void)insertText:(NSString*)text
{
    if (self.returnKeyType == UIReturnKeyDone && [text isEqualToString:@"\n"])
    {
        [self unmarkText];
        if ([self owner] && [self owner] == FocusedBox())
        {
            content.host->ReturnKey();
            [content finishEditing];
        }
        return;
    }
    [super insertText:text];
}

- (void)copy:(id)sender
{
    [self unmarkText];
    if (![self owner] || self.secureTextEntry) return;
    if (!document->Copy()) NSLog(@"Cannot copy the selection.");
}

- (void)cut:(id)sender
{
    [self unmarkText];
    if (![self owner] || self.secureTextEntry) return;
    if (!document->Cut()) NSLog(@"Cannot cut the selection.");
    else if ([self owner]) [self loadDocument];
}

- (void)paste:(id)sender
{
    [self unmarkText];
    if (![self owner]) return;
    if (!document->Paste()) NSLog(@"Cannot paste text.");
    else if ([self owner]) [self loadDocument];
}
@end

@implementation GacView (Input)
- (void)finishEditing
{
    auto editor = self.editor;
    if (!editor) return;
    [editor unmarkText];
    if (auto box = [editor owner]; box && box == FocusedBox())
        box->GetRelatedControlHost()->GetGraphicsHost()->ClearFocus();
    editor.delegate = nil;
    [editor resignFirstResponder];
    [editor removeFromSuperview];
    self.editor = nil;
    self.transform = CGAffineTransformIdentity;
}

- (void)updateEditor
{
    auto box = FocusedBox();
    if (self.editor && (!box || [self.editor owner] != box)) [self finishEditing];
    if (!box) return;
    if (!self.editor)
    {
        self.editor = [[GacEditor alloc] initWithBox:box inView:self];
        // The host is itself an accessibility element. Keep the text input
        // alongside it so UIKit can expose the focused editor independently.
        [self.superview addSubview:self.editor];
    }
    auto bounds = box->GetBoundsComposition()->GetGlobalBounds();
    auto offset = box->GetRelatedControlHost()->GetNativeWindow()->GetRenderingOffset();
    auto frame = CGRectMake(bounds.x1 + offset.x.value, bounds.y1 + offset.y.value, bounds.Width(), bounds.Height());
    // A fixed-position control may still extend past the resized viewport.
    self.transform = CGAffineTransformMakeTranslation(0, MIN(0, self.bounds.size.height - CGRectGetMaxY(frame)));
    self.editor.frame = [self convertRect:CGRectInset(frame, 2, 2) toView:self.superview];
    if (!self.editor.isFirstResponder) [self.editor becomeFirstResponder];
}
@end
