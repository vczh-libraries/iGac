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

// Both responders use the same document and selection bridge.
@protocol GacTextInput <UITextInput>
@property(nonatomic, copy) NSString* text;
@property(nonatomic, strong) UIFont* font;
@property(nonatomic, strong) UIColor* textColor;
@end

@interface GacTextView : UITextView <GacTextInput>
@end

@interface GacPasswordField : UITextField <GacTextInput>
@end

@interface GacEditor : NSObject <UITextViewDelegate, UITextFieldDelegate>
{
    __weak GacView* content;
    GuiControl* box;
    GuiDocumentCommonInterface* document;
    vl::Ptr<GuiDisposedFlag> lifetime;
    vl::Ptr<compositions::IGuiGraphicsEventHandler> textChanged;
    WString synced;
}
@property(nonatomic, readonly) UIView<GacTextInput>* input;
@property(nonatomic) BOOL updating;
- (instancetype)initWithBox:(GuiControl*)control inView:(GacView*)view;
- (GuiControl*)owner;
- (void)commit;
- (BOOL)handleReturn:(NSString*)text;
- (void)copy:(id)sender;
- (void)cut:(id)sender;
- (void)paste:(id)sender;
@end

@implementation GacEditor
- (GuiControl*)owner
{
    return content.editor == self && !lifetime->IsDisposed() ? box : nullptr;
}

- (instancetype)initWithBox:(GuiControl*)control inView:(GacView*)view
{
    self = [super init];
    if (self)
    {
        content = view;
        box = control;
        lifetime = box->GetDisposedFlag();
        document = dynamic_cast<GuiDocumentCommonInterface*>(box);
        auto line = dynamic_cast<GuiSinglelineTextBox*>(box);
        if (line && line->GetPasswordChar())
        {
            auto field = [GacPasswordField new];
            field.secureTextEntry = YES;
            field.textContentType = UITextContentTypePassword;
            field.autocorrectionType = UITextAutocorrectionTypeNo;
            field.autocapitalizationType = UITextAutocapitalizationTypeNone;
            field.spellCheckingType = UITextSpellCheckingTypeNo;
            field.smartQuotesType = UITextSmartQuotesTypeNo;
            field.smartDashesType = UITextSmartDashesTypeNo;
            field.smartInsertDeleteType = UITextSmartInsertDeleteTypeNo;
            field.inlinePredictionType = UITextInlinePredictionTypeNo;
            if (@available(iOS 18.0, *)) field.writingToolsBehavior = UIWritingToolsBehaviorNone;
            field.delegate = self;
            [field addTarget:self action:@selector(commit) forControlEvents:UIControlEventEditingChanged];
            _input = field;
        }
        else
        {
            auto textView = [[GacTextView alloc] initWithFrame:CGRectZero textContainer:nil];
            if (line)
            {
                textView.textContainer.maximumNumberOfLines = 1;
                textView.textContainer.widthTracksTextView = NO;
                textView.textContainer.size = CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX);
            }
            textView.delegate = self;
            _input = textView;
        }
        if (line) _input.returnKeyType = UIReturnKeyDone;
        _input.font = CreateFontWithGacFont(box->GetDisplayFont());
        _input.backgroundColor = UIColor.secondarySystemBackgroundColor;
        _input.textColor = UIColor.labelColor;

        // SetText raises TextChanged synchronously, even inside ReturnKey.
        // Refresh before UIKit can apply the next key to the old text.
        __weak GacEditor* editor = self;
        textChanged = box->TextChanged.AttachLambda([editor](compositions::GuiGraphicsComposition*, compositions::GuiEventArgs&) {
            [editor loadDocument:NO];
        });
    }
    return self;
}

- (void)dealloc
{
    if (!lifetime->IsDisposed()) box->TextChanged.Detach(textChanged);
}

- (void)loadDocument:(BOOL)force
{
    if (![self owner]) return;
    auto text = document->GetDocument()->GetTextForReading(L"\n");
    if (!force && synced == text) return;
    // Discard any marked text. UIKit may synchronously notify the delegate.
    _updating = YES;
    if (_input.markedTextRange) [_input unmarkText];
    synced = text;
    _input.text = WStringToNSString(synced);
    auto a = Offset(synced, document->GetCaretBegin());
    auto b = Offset(synced, document->GetCaretEnd());
    auto start = [_input positionFromPosition:_input.beginningOfDocument offset:MIN(a, b)];
    auto end = [_input positionFromPosition:_input.beginningOfDocument offset:MAX(a, b)];
    _input.selectedTextRange = [_input textRangeFromPosition:start toPosition:end];
    _updating = NO;
}

- (void)beginEditing
{
    // A secure field normally clears prefilled text on the first keystroke.
    // Consume that first edit before populating it, without revealing a character.
    _updating = YES;
    if ([_input becomeFirstResponder])
    {
        if (_input.secureTextEntry) [_input insertText:@""];
        [self loadDocument:YES];
    }
}

- (void)commit
{
    if (![self owner] || _updating || _input.markedTextRange) return;
    auto before = synced;
    auto after = ToGacString(_input.text);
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
        // Our own TextChanged notification should preserve UIKit's selection.
        synced = after;
        document->EditText(Position(before, start), Position(before, oldEnd), true, paragraphs);
        if (![self owner] || synced != after) return;
    }
    auto range = _input.selectedTextRange;
    if (!range) return;
    auto a = [_input offsetFromPosition:_input.beginningOfDocument toPosition:range.start];
    auto b = [_input offsetFromPosition:_input.beginningOfDocument toPosition:range.end];
    auto begin = Position(after, ToGacString([_input.text substringToIndex:a]).Length());
    auto end = Position(after, ToGacString([_input.text substringToIndex:b]).Length());
    if (document->GetCaretBegin() != begin || document->GetCaretEnd() != end) document->SetCaret(begin, end);
}

- (void)textViewDidChange:(UITextView*)textView
{
    [self commit];
}

- (void)textViewDidChangeSelection:(UITextView*)textView
{
    [self commit];
}

- (void)textFieldDidChangeSelection:(UITextField*)textField
{
    [self commit];
}

- (BOOL)textFieldShouldReturn:(UITextField*)textField
{
    [self submit];
    return NO;
}

- (BOOL)handleReturn:(NSString*)text
{
    if (_input.returnKeyType != UIReturnKeyDone || ![text isEqualToString:@"\n"]) return NO;
    [self submit];
    return YES;
}

- (void)commitPendingText
{
    if (_input.markedTextRange) [_input unmarkText];
    else [self commit];
}

- (void)submit
{
    [self commitPendingText];
    if ([self owner] && [self owner] == FocusedBox())
    {
        content.host->ReturnKey();
        [content finishEditing];
    }
}

- (void)copy:(id)sender
{
    [self commitPendingText];
    if ([self owner] && !document->Copy()) NSLog(@"Cannot copy the selection.");
}

- (void)cut:(id)sender
{
    [self commitPendingText];
    if ([self owner] && !document->Cut()) NSLog(@"Cannot cut the selection.");
}

- (void)paste:(id)sender
{
    [self commitPendingText];
    if ([self owner] && !document->Paste()) NSLog(@"Cannot paste text.");
}
@end

@implementation GacTextView
- (void)setMarkedText:(NSString*)text selectedRange:(NSRange)range
{
    auto editor = (GacEditor*)self.delegate;
    editor.updating = YES;
    [super setMarkedText:text selectedRange:range];
    editor.updating = NO;
}

- (void)unmarkText
{
    [super unmarkText];
    [(GacEditor*)self.delegate commit];
}

- (void)insertText:(NSString*)text
{
    if (![(GacEditor*)self.delegate handleReturn:text]) [super insertText:text];
}

- (void)copy:(id)sender { [(GacEditor*)self.delegate copy:sender]; }
- (void)cut:(id)sender { [(GacEditor*)self.delegate cut:sender]; }
- (void)paste:(id)sender { [(GacEditor*)self.delegate paste:sender]; }
@end

@implementation GacPasswordField
- (void)insertText:(NSString*)text
{
    if (![(GacEditor*)self.delegate handleReturn:text]) [super insertText:text];
}

- (void)copy:(id)sender {}
- (void)cut:(id)sender {}
- (void)paste:(id)sender { [(GacEditor*)self.delegate paste:sender]; }
@end

@implementation GacView (Input)
- (void)finishEditing
{
    auto editor = self.editor;
    if (!editor) return;
    [editor commitPendingText];
    if (auto box = [editor owner]; box && box == FocusedBox())
        box->GetRelatedControlHost()->GetGraphicsHost()->ClearFocus();
    self.editor = nil;
    [editor.input resignFirstResponder];
    [editor.input removeFromSuperview];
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
        [self.superview addSubview:self.editor.input];
    }
    auto bounds = box->GetBoundsComposition()->GetGlobalBounds();
    auto offset = box->GetRelatedControlHost()->GetNativeWindow()->GetRenderingOffset();
    auto frame = CGRectMake(bounds.x1 + offset.x.value, bounds.y1 + offset.y.value, bounds.Width(), bounds.Height());
    // A fixed-position control may still extend past the resized viewport.
    self.transform = CGAffineTransformMakeTranslation(0, MIN(0, self.bounds.size.height - CGRectGetMaxY(frame)));
    self.editor.input.frame = [self convertRect:CGRectInset(frame, 2, 2) toView:self.superview];
    if (!self.editor.input.isFirstResponder) [self.editor beginEditing];
}
@end
