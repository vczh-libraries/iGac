#import <XCTest/XCTest.h>
#import <UIKit/UIKit.h>

@interface SampleTouch : UITouch
@property(nonatomic) CGPoint position;
@end
@implementation SampleTouch
- (CGPoint)locationInView:(UIView*)view { return self.position; }
- (NSTimeInterval)timestamp { return NSProcessInfo.processInfo.systemUptime; }
@end

@interface HostedTests : XCTestCase
@end
@implementation HostedTests
- (void)setUp
{
    [super setUp];
    NSPredicate* ready = [NSPredicate predicateWithBlock:^BOOL(UIView* view, NSDictionary* bindings) {
        return ![view.accessibilityValue containsString:@"frames=0 "] &&
            CGRectEqualToRect(view.frame, view.superview.safeAreaLayoutGuide.layoutFrame);
    }];
    [self expectationForPredicate:ready evaluatedWithObject:self.content handler:nil];
    [self waitForExpectationsWithTimeout:5 handler:nil];
}

- (UIView*)content
{
    UIWindowScene* scene = (UIWindowScene*)UIApplication.sharedApplication.connectedScenes.anyObject;
    UIView* content = scene.keyWindow.rootViewController.view.subviews.firstObject;
    XCTAssertEqualObjects(content.accessibilityIdentifier, @"travel");
    return content;
}

@end

@interface TouchTests : HostedTests
@end
@implementation TouchTests
- (void)testDragBeforeRelease
{
    UIView* content = self.content;
    SampleTouch* finger = [SampleTouch new];
    finger.position = CGPointMake(160, 560);
    NSSet* touches = [NSSet setWithObject:finger];
    [content touchesBegan:touches withEvent:nil];
    finger.position = CGPointMake(160, 450);
    [content touchesMoved:touches withEvent:nil];
    XCTAssertTrue([content.accessibilityValue containsString:@"scroll=110 "], @"%@", content.accessibilityValue);
    finger.position = CGPointMake(160, 510);
    [content touchesMoved:touches withEvent:nil];
    XCTAssertTrue([content.accessibilityValue containsString:@"scroll=50 "], @"%@", content.accessibilityValue);
    [content touchesEnded:touches withEvent:nil];
}

- (void)testPlatformCancellation
{
    UIView* content = self.content;
    SampleTouch* left = [SampleTouch new];
    SampleTouch* right = [SampleTouch new];
    left.position = CGPointMake(100, 117);
    right.position = CGPointMake(160, 117);
    NSSet* fingers = [NSSet setWithObjects:left, right, nil];
    [content touchesBegan:fingers withEvent:nil];
    XCTAssertTrue([content.accessibilityValue containsString:@"points=2 contacts=2"], @"%@", content.accessibilityValue);
    [content touchesCancelled:fingers withEvent:nil];
    XCTAssertTrue([content.accessibilityValue containsString:@"contacts=0 canceled=1"], @"%@", content.accessibilityValue);
    XCTAssertTrue([content.accessibilityValue containsString:@"clicks=0 "]);
    NSSet* tap = [NSSet setWithObject:left];
    [content touchesBegan:tap withEvent:nil];
    [content touchesEnded:tap withEvent:nil];
    XCTAssertTrue([content.accessibilityValue hasPrefix:@"clicks=1 "], @"%@", content.accessibilityValue);
}
@end

// Read the GacUI controls independently of the UIKit editing surface.
@interface UIView (TravelNotes)
- (NSString*)noteText;
- (NSString*)stopText;
@end

@interface InputTests : HostedTests
@end
@implementation InputTests

- (UITextView*)tapX:(CGFloat)x y:(CGFloat)y
{
    UIView* page = self.content;
    SampleTouch* finger = [SampleTouch new];
    finger.position = CGPointMake(x, y);
    NSSet* touches = [NSSet setWithObject:finger];
    [page touchesBegan:touches withEvent:nil];
    [page touchesEnded:touches withEvent:nil];
    for (UIView* child in page.superview.subviews)
        if ([child isKindOfClass:UITextView.class] && child.isFirstResponder) return (UITextView*)child;
    return nil;
}

- (UITextView*)emptyNotes
{
    UITextView* editor = [self tapX:100 y:self.content.bounds.size.height - 48];
    XCTAssertNotNil(editor);
    [editor selectAll:nil];
    [editor deleteBackward];
    XCTAssertEqualObjects(self.content.noteText, @"");
    return editor;
}

- (void)tearDown
{
    [self tapX:40 y:35];
    [super tearDown];
}

- (void)testCompositionAndFocus
{
    UIView* page = self.content;
    UITextView* editor = self.emptyNotes;
    [editor insertText:@"Go"];
    XCTAssertEqualObjects(page.noteText, @"Go");
    [editor setMarkedText:@"n" selectedRange:NSMakeRange(1, 0)];
    [editor setMarkedText:@"ni" selectedRange:NSMakeRange(2, 0)];
    XCTAssertNotNil(editor.markedTextRange);
    XCTAssertEqualObjects(editor.text, @"Goni");
    XCTAssertNotNil(editor.window);
    XCTAssertFalse(editor.hidden);
    XCTAssertEqualObjects(page.noteText, @"Go");
    [editor insertText:@"你"];
    XCTAssertEqualObjects(page.noteText, @"Go你");
    [editor insertText:@"🙂"];
    XCTAssertEqualObjects(page.noteText, @"Go你🙂");
    [editor deleteBackward];
    XCTAssertEqualObjects(page.noteText, @"Go你");
    [editor insertText:@"\n"];
    XCTAssertEqualObjects(page.noteText, @"Go你\r\n");
    [editor setMarkedText:@"hao" selectedRange:NSMakeRange(3, 0)];
    XCTAssertEqualObjects(editor.text, @"Go你\nhao");
    UITextView* next = [self tapX:70 y:232];
    XCTAssertNotNil(next);
    XCTAssertFalse(editor.isFirstResponder);
    XCTAssertEqualObjects(page.noteText, @"Go你\r\nhao");
    XCTAssertEqualObjects(page.stopText, @"下一站  Next stop");
    [editor insertText:@"late"];
    [editor unmarkText];
    [next selectAll:nil];
    [next insertText:@"Tokyo"];
    [next insertText:@"\n"];
    XCTAssertEqualObjects(page.stopText, @"Tokyo");
    XCTAssertEqualObjects(page.noteText, @"Go你\r\nhao");
    XCTAssertFalse(next.isFirstResponder);
}

- (void)testRangeAndClipboard
{
    UIView* page = self.content;
    UITextView* editor = self.emptyNotes;
    [editor insertText:@"A🙂旧文End"];
    UITextPosition* start = [editor positionFromPosition:editor.beginningOfDocument offset:3];
    UITextRange* middle = [editor textRangeFromPosition:start toPosition:[editor positionFromPosition:start offset:2]];
    [editor replaceRange:middle withText:@"新"];
    XCTAssertEqualObjects(page.noteText, @"A🙂新End");
    [editor selectAll:nil];
    [editor copy:nil];
    XCTAssertEqualObjects(UIPasteboard.generalPasteboard.string, @"A🙂新End");
    XCTAssertEqualObjects(page.noteText, @"A🙂新End");
    editor.selectedRange = NSMakeRange(1, 3);
    [editor cut:nil];
    XCTAssertEqualObjects(UIPasteboard.generalPasteboard.string, @"🙂新");
    XCTAssertEqualObjects(page.noteText, @"AEnd");
    [editor paste:nil];
    XCTAssertEqualObjects(page.noteText, @"A🙂新End");
    [editor selectAll:nil];
    [editor cut:nil];
    XCTAssertEqualObjects(page.noteText, @"");
    [editor paste:nil];
    XCTAssertEqualObjects(page.noteText, @"A🙂新End");
}

- (void)testPasswordTraits
{
    UITextView* editor = [self tapX:self.content.bounds.size.width - 64 y:232];
    XCTAssertTrue(editor.secureTextEntry);
    XCTAssertEqualObjects(editor.textContentType, UITextContentTypePassword);
    XCTAssertEqual(editor.autocorrectionType, UITextAutocorrectionTypeNo);
    XCTAssertEqual(editor.spellCheckingType, UITextSpellCheckingTypeNo);
    XCTAssertEqual(editor.autocapitalizationType, UITextAutocapitalizationTypeNone);
    XCTAssertEqual(editor.smartQuotesType, UITextSmartQuotesTypeNo);
    XCTAssertEqual(editor.smartDashesType, UITextSmartDashesTypeNo);
    XCTAssertEqual(editor.smartInsertDeleteType, UITextSmartInsertDeleteTypeNo);
    XCTAssertEqual(editor.inlinePredictionType, UITextInlinePredictionTypeNo);
    if (@available(iOS 18.0, *)) XCTAssertEqual(editor.writingToolsBehavior, UIWritingToolsBehaviorNone);
    NSInteger changes = UIPasteboard.generalPasteboard.changeCount;
    [editor selectAll:nil];
    [editor copy:nil];
    [editor cut:nil];
    XCTAssertEqual(UIPasteboard.generalPasteboard.changeCount, changes);
    XCTAssertEqualObjects(editor.text, @"1234");
    UITextView* other = [self tapX:70 y:232];
    XCTAssertNotNil(other);
    XCTAssertFalse(other.secureTextEntry);
}
@end
