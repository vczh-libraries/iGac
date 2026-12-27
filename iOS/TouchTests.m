#import <XCTest/XCTest.h>
#import <UIKit/UIKit.h>

@interface SampleTouch : UITouch
@property(nonatomic) CGPoint position;
@end
@implementation SampleTouch
- (CGPoint)locationInView:(UIView*)view { return self.position; }
- (NSTimeInterval)timestamp { return NSProcessInfo.processInfo.systemUptime; }
@end

@interface TouchTests : XCTestCase
@end
@implementation TouchTests
- (UIView*)content
{
    UIWindowScene* scene = (UIWindowScene*)UIApplication.sharedApplication.connectedScenes.anyObject;
    UIView* content = scene.keyWindow.rootViewController.view.subviews.firstObject;
    XCTAssertEqualObjects(content.accessibilityIdentifier, @"travel");
    return content;
}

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
