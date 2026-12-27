#import <XCTest/XCTest.h>
#import <UIKit/UIKit.h>

@interface InterfaceTests : XCTestCase
@end
@implementation InterfaceTests

- (UIImage*)save:(NSString*)name
{
    UIImage* image = XCUIScreen.mainScreen.screenshot.image;
    // A landscape UIImage can still carry a portrait CGImage. Apply its
    // orientation before both pixel assertions and attachment export.
    if (image.imageOrientation != UIImageOrientationUp)
    {
        UIGraphicsImageRenderer* renderer = [[UIGraphicsImageRenderer alloc] initWithSize:image.size];
        image = [renderer imageWithActions:^(UIGraphicsImageRendererContext* context) {
            [image drawAtPoint:CGPointZero];
        }];
    }
    XCTAttachment* shot = [XCTAttachment attachmentWithData:UIImagePNGRepresentation(image) uniformTypeIdentifier:@"public.png"];
    shot.name = name;
    shot.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:shot];
    return image;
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
    UIImage* launch = [self save:@"Launch"];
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
    [self save:@"Scrolled"];
    XCTAssertEqualWithAccuracy([self read:@"scroll" on:page], 220, 8);
    [page pinchWithScale:0.6 velocity:-1];
    NSLog(@"Pinch %@", page.value);
    XCTAssertEqual([self read:@"points" on:page], 2);
    XCTAssertEqual([self read:@"contacts" on:page], 0);

    [at(175) tap];
    NSLog(@"Menu %@", page.value);
    [self save:@"Menu"];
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

- (void)tapButton:(XCUIElement*)page
{
    XCUICoordinate* origin = [page coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    [[origin coordinateWithOffset:CGVectorMake(90, 117)] tap];
    XCTAssertEqual([self read:@"clicks" on:page], 1);
}

- (void)testKeyboardAndBackground
{
    XCUIApplication* app = [XCUIApplication new];
    [app launch];
    XCUIElement* page = app.otherElements[@"travel"];
    XCTAssertTrue([page waitForExistenceWithTimeout:10]);
    XCUIElement* keyboard = app.keyboards.firstMatch;
    CGRect before = page.frame;
    XCTAssertFalse(keyboard.exists);
    XCTAssertEqualWithAccuracy([self read:@"bottom" on:page], before.size.height - 16, 2);
    [self save:@"BeforeKeyboard"];
    [[[page coordinateWithNormalizedOffset:CGVectorMake(0, 1)] coordinateWithOffset:CGVectorMake(90, -48)] tap];
    XCTAssertTrue([keyboard waitForExistenceWithTimeout:5]);
    [app.keys[@"n"] tap];
    [app.keys[@"i"] tap];
    XCTAssertEqualObjects(app.textViews.firstMatch.value, @"ni");
    XCTAssertTrue([page.value hasSuffix:@"notes="], @"%@", page.value);
    XCUIElement* candidate = app.cells[@"你"];
    XCTAssertTrue([candidate waitForExistenceWithTimeout:3]);
    [self save:@"Marked"];
    [candidate tap];
    XCTAssertTrue([page.value hasSuffix:@"notes=你"], @"%@", page.value);
    [app typeText:@"Go"];
    XCTAssertTrue([page.value hasSuffix:@"notes=你Go"], @"%@", page.value);
    NSInteger top = [self read:@"top" on:page];
    NSInteger bottom = [self read:@"bottom" on:page];
    NSLog(@"Editing %@ page=%@ keyboard=%@", page.value, NSStringFromCGRect(page.frame), NSStringFromCGRect(keyboard.frame));
    XCTAssertGreaterThanOrEqual(top, 0);
    XCTAssertLessThan(page.frame.size.height, before.size.height);
    XCTAssertEqualWithAccuracy(CGRectGetMinY(app.textViews.firstMatch.frame), CGRectGetMinY(page.frame) + top + 2, 1);
    XCTAssertLessThanOrEqual(CGRectGetMaxY(app.textViews.firstMatch.frame), CGRectGetMaxY(page.frame));
    XCTAssertEqual(bottom - top, 64);
    XCTAssertLessThanOrEqual(CGRectGetMinY(page.frame) + bottom, CGRectGetMinY(keyboard.frame));
    [self save:@"Keyboard"];
    NSInteger frames = [self read:@"frames" on:page];
    NSInteger ticks = [self read:@"ticks" on:page];
    [XCUIDevice.sharedDevice pressButton:XCUIDeviceButtonHome];
    XCTAssertTrue([app waitForState:XCUIApplicationStateRunningBackground timeout:5] ||
                  app.state == XCUIApplicationStateRunningBackgroundSuspended);
    [NSThread sleepForTimeInterval:1];
    [app activate];
    XCTAssertTrue([keyboard waitForExistenceWithTimeout:5]);
    XCTAssertEqual([self read:@"resumes" on:page], 1);
    XCTAssertEqual([self read:@"bgFrames" on:page], 0);
    XCTAssertEqual([self read:@"bgTicks" on:page], 0);
    XCTAssertTrue([page.value hasSuffix:@"notes=你Go"]);
    [app typeText:@"!"];
    NSLog(@"Resumed %@", page.value);
    XCTAssertTrue([page.value hasSuffix:@"notes=你Go!"]);
    XCTAssertGreaterThan([self read:@"frames" on:page], frames);
    XCTAssertGreaterThan([self read:@"ticks" on:page], ticks);
    [self tapButton:page];
    XCTAssertTrue([keyboard waitForNonExistenceWithTimeout:5]);
    XCTAssertTrue(CGRectEqualToRect(before, page.frame));
    XCTAssertEqualWithAccuracy([self read:@"bottom" on:page], before.size.height - 16, 2);
    [self save:@"AfterKeyboard"];
}

- (void)testKeyboardReturnClearsStop
{
    XCUIApplication* app = [XCUIApplication new];
    app.launchArguments = @[@"-clearOnReturn"];
    [app launch];
    XCUIElement* page = app.otherElements[@"travel"];
    XCTAssertTrue([page waitForExistenceWithTimeout:10]);
    [[[page coordinateWithNormalizedOffset:CGVectorMake(0, 0)] coordinateWithOffset:CGVectorMake(70, 232)] tap];
    XCUIElement* keyboard = app.keyboards.firstMatch;
    XCTAssertTrue([keyboard waitForExistenceWithTimeout:5]);
    [app typeText:@"Go"];
    XCTAssertTrue([page.value hasSuffix:@" stop=下一站Go  Next stop notes="], @"%@", page.value);
    [app typeText:@"\n"];
    XCTAssertTrue([keyboard waitForNonExistenceWithTimeout:5]);
    XCTAssertTrue([page.value hasSuffix:@" stop= notes="], @"%@", page.value);
}

- (void)testRotation
{
    XCUIApplication* app = [XCUIApplication new];
    [app launch];
    XCUIElement* page = app.otherElements[@"travel"];
    XCTAssertTrue([page waitForExistenceWithTimeout:10]);
    CGRect portrait = page.frame;
    XCTAssertGreaterThan(portrait.size.height, portrait.size.width);
    [self save:@"Portrait"];
    [self addTeardownBlock:^{ XCUIDevice.sharedDevice.orientation = UIDeviceOrientationPortrait; }];
    XCUIDevice.sharedDevice.orientation = UIDeviceOrientationLandscapeLeft;
    NSPredicate* rotated = [NSPredicate predicateWithBlock:^BOOL(XCUIElement* view, NSDictionary* bindings) {
        CGRect frame = view.frame;
        return frame.size.width > frame.size.height && fabs(frame.size.height - 16 - [self read:@"bottom" on:view]) < 1;
    }];
    [self expectationForPredicate:rotated evaluatedWithObject:page handler:nil];
    [self waitForExpectationsWithTimeout:5 handler:nil];
    XCTAssertGreaterThan(page.frame.size.width, page.frame.size.height);
    UIImage* landscape = [self save:@"Landscape"];
    XCTAssertTrue(CGSizeEqualToSize(landscape.size, app.frame.size));
    [self checkHeader:landscape page:page.frame scale:3];
    XCTAssertEqualWithAccuracy([self read:@"left" on:page], page.frame.size.width / 2 + 8, 1);
    XCTAssertEqualWithAccuracy([self read:@"bottom" on:page], page.frame.size.height - 16, 2);
    [self tapButton:page];
    XCUIDevice.sharedDevice.orientation = UIDeviceOrientationPortrait;
    NSPredicate* restored = [NSPredicate predicateWithBlock:^BOOL(XCUIElement* view, NSDictionary* bindings) {
        return CGRectEqualToRect(portrait, view.frame);
    }];
    [self expectationForPredicate:restored evaluatedWithObject:page handler:nil];
    [self waitForExpectationsWithTimeout:5 handler:nil];
}
@end
