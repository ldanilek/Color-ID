#import <XCTest/XCTest.h>

@interface ColorIDUITests : XCTestCase
@property (nonatomic, strong) XCUIApplication *app;
@end

@implementation ColorIDUITests

- (void)setUp
{
    self.continueAfterFailure = NO;
    self.app = [[XCUIApplication alloc] init];
    [self.app launch];
    XCTAssertTrue([self.app.buttons[@"cameraButton"] waitForExistenceWithTimeout:15]);
}

- (void)testLaunchShowsMainControls
{
    for (NSString *identifier in @[@"cameraButton", @"libraryButton", @"samplesButton", @"helpButton", @"searchButton"]) {
        XCTAssertTrue(self.app.buttons[identifier].exists, @"%@ missing", identifier);
    }
}

- (void)testHelpScreenOpensAndDismisses
{
    [self.app.buttons[@"helpButton"] tap];
    XCTAssertTrue([self.app.navigationBars[@"Color Identifier"] waitForExistenceWithTimeout:10]);
    XCTAssertTrue([self.app.webViews[@"helpWebView"] waitForExistenceWithTimeout:10]);
    [self.app.navigationBars[@"Color Identifier"].buttons.firstMatch tap];
    XCTAssertTrue([self.app.buttons[@"helpButton"] waitForExistenceWithTimeout:10]);
}

- (void)testSearchColorByNameReturnsResults
{
    [self.app.buttons[@"searchButton"] tap];
    XCUIElement *searchField = self.app.searchFields.firstMatch;
    XCTAssertTrue([searchField waitForExistenceWithTimeout:10]);
    [searchField tap];
    [searchField typeText:@"blue"];
    XCUIElement *firstResult = self.app.cells.firstMatch;
    XCTAssertTrue([firstResult waitForExistenceWithTimeout:10]);
    [firstResult tap];
    XCTAssertTrue([self.app.buttons[@"samplesButton"] waitForExistenceWithTimeout:10]);
}

- (void)testPickSampleImageAndSampleColor
{
    [self.app.buttons[@"samplesButton"] tap];
    XCTAssertTrue([self.app.navigationBars[@"Choose Sample Image"] waitForExistenceWithTimeout:10]);
    XCUIElement *firstSample = self.app.cells.firstMatch;
    XCTAssertTrue([firstSample waitForExistenceWithTimeout:10]);
    [firstSample tap];
    XCUIElement *scrollView = self.app.scrollViews[@"Image scroll view"];
    XCTAssertTrue([scrollView waitForExistenceWithTimeout:10]);
    [scrollView tap];
    XCTAssertTrue(self.app.buttons[@"samplesButton"].isHittable);
}

- (void)testCameraWithoutHardwareReturnsToMainScreen
{
    [self.app.buttons[@"cameraButton"] tap];
    XCUIApplication *springboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    XCUIElement *allow = springboard.alerts.buttons[@"Allow"];
    if ([allow waitForExistenceWithTimeout:3]) [allow tap];
    XCUIElement *ok = self.app.alerts[@"No Camera"].buttons[@"Ok"];
    BOOL sawAlert = [ok waitForExistenceWithTimeout:10];
    XCTAttachment *shot = [XCTAttachment attachmentWithScreenshot:[XCUIScreen mainScreen].screenshot];
    shot.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:shot];
    XCTAssertTrue(sawAlert, @"Expected the No Camera alert on a device without a camera");
    [ok tap];
    XCTAssertTrue([self.app.buttons[@"helpButton"] waitForExistenceWithTimeout:10]);
}

@end
