#import <XCTest/XCTest.h>
#import <UIKit/UIKit.h>

@interface InterfaceTests : XCTestCase
@end
@implementation InterfaceTests

- (UIImage*)save:(NSString*)name app:(XCUIApplication*)app
{
    XCUIScreenshot* screenshot = app.screenshot;
    XCTAttachment* shot = [XCTAttachment attachmentWithScreenshot:screenshot];
    shot.name = name;
    shot.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:shot];
    return screenshot.image;
}

- (NSInteger)read:(NSString*)field on:(XCUIElement*)page
{
    NSString* value = page.value;
    for (NSString* item in [value componentsSeparatedByString:@" "])
        if ([item hasPrefix:[field stringByAppendingString:@"="]])
            return [item substringFromIndex:field.length + 1].integerValue;
    XCTFail(@"Missing %@ in %@", field, value);
    return -1;
}

// Inspect the rendered screenshot independently of the controls' accessibility values.
- (void)checkHeader:(UIImage*)image page:(CGRect)page scale:(CGFloat)scale
{
    CGImageRef header = CGImageCreateWithImageInRect(image.CGImage,
        CGRectMake((page.origin.x + 18) * scale, (page.origin.y + 14) * scale, 280 * scale, 66 * scale));
    XCTAssertNotEqual(header, NULL);
    if (!header) return;
    unsigned char pixels[66][280][4];
    CGColorSpaceRef colors = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef context = CGBitmapContextCreate(pixels, 280, 66, 8, 280 * 4, colors, kCGImageAlphaPremultipliedLast);
    CGContextTranslateCTM(context, 0, 66);
    CGContextScaleCTM(context, 1, -1);
    CGContextDrawImage(context, CGRectMake(0, 0, 280, 66), header);
    CGContextRelease(context);
    CGColorSpaceRelease(colors);
    CGImageRelease(header);

    // The outer corner is the neutral window background, the inset is blue.
    XCTAssertLessThan(abs(pixels[1][1][2] - pixels[1][1][0]), 12);
    XCTAssertGreaterThan(pixels[12][12][2] - pixels[12][12][0], 45);
    int icon = 0, chinese = 0, english = 0;
    for (int y = 12; y < 54; y++)
        for (int x = 0; x < 280; x++)
        {
            if (pixels[y][x][0] < 185) continue;
            if (x < 54) icon++;
            else if (x < 143) chinese++;
            else if (x >= 165) english++;
        }
    XCTAssertGreaterThan(icon, 100);
    XCTAssertGreaterThan(chinese, 160);
    XCTAssertGreaterThan(english, 160);
}

- (void)testTravel
{
    XCUIApplication* app = [XCUIApplication new];
    [app launch];
    XCUIElement* page = app.otherElements[@"travel"];
    XCTAssertTrue([page waitForExistenceWithTimeout:10]);
    XCUICoordinate* origin = [page coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    CGFloat middle = page.frame.size.width / 2;
    XCUICoordinate* (^at)(CGFloat) = ^(CGFloat y) {
        return [origin coordinateWithOffset:CGVectorMake(middle, y)];
    };
    NSLog(@"Launch %@ %@", page.value, NSStringFromCGRect(page.frame));
    UIImage* launch = [self save:@"Launch" app:app];
    CGFloat scale = CGImageGetWidth(launch.CGImage) / app.frame.size.width;
    XCTAssertEqual(scale, 3);
    [self checkHeader:launch page:page.frame scale:scale];
    XCTAssertGreaterThan(CGRectGetMinY(page.frame), CGRectGetMinY(app.frame));
    XCTAssertLessThan(CGRectGetMaxY(page.frame), CGRectGetMaxY(app.frame));
    XCTAssertEqual([self read:@"scale" on:page], 3);
    XCTAssertGreaterThan([self read:@"frames" on:page], 0);
    XCTAssertEqual([self read:@"clicks" on:page], 0);
    [at(117) tap];
    [at(117) tap];
    XCTAssertEqual([self read:@"clicks" on:page], 2);
    [at(630) pressForDuration:0.15 thenDragToCoordinate:at(410)];
    NSLog(@"Scrolled %@", page.value);
    [self save:@"Scrolled" app:app];
    XCTAssertEqualWithAccuracy([self read:@"scroll" on:page], 220, 8);
    [page pinchWithScale:0.6 velocity:-1];
    NSLog(@"Pinch %@", page.value);
    XCTAssertEqual([self read:@"points" on:page], 2);
    XCTAssertEqual([self read:@"contacts" on:page], 0);

    [at(175) tap];
    NSLog(@"Menu %@", page.value);
    [self save:@"Menu" app:app];
    XCTAssertEqual([self read:@"open" on:page], 1);
    XCTAssertEqual(app.windows.count, 1u);
    [at(235) tap];
    NSLog(@"Chosen %@", page.value);
    XCTAssertEqual([self read:@"choice" on:page], 1);
    XCTAssertEqual([self read:@"open" on:page], 0);
    [at(175) tap];
    XCTAssertEqual([self read:@"open" on:page], 1);
    [at(45) tap];
    XCTAssertEqual([self read:@"open" on:page], 0);
    XCTAssertEqual([self read:@"choice" on:page], 1);
    [NSThread sleepForTimeInterval:1];
    NSInteger frames = [self read:@"frames" on:page];
    [NSThread sleepForTimeInterval:5];
    NSInteger after = [self read:@"frames" on:page];
    NSLog(@"Idle frames in five seconds: %ld -> %ld", (long)frames, (long)after);
    XCTAssertEqual(frames, after);
}
@end
