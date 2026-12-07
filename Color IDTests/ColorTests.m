//
//  ColorTests.m
//  Color ID
//
//  Created by Lee Danilek on 7/28/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ColorTests.h"

@implementation ColorTests

- (void)testColorNames
{
    UIColor *color = [UIColor colorWithRed:.88 green:.44 blue:.17 alpha:1];
    NSString *nameOfOrangeColor = [color name];
    XCTAssertEqualObjects(nameOfOrangeColor, @"orange", @"wrong color");
    
    color = [UIColor colorWithRed:.81 green:.37 blue:.07 alpha:1];
    XCTAssertEqualObjects([color name], @"orange", @"orange");
    
    color = [UIColor colorWithRed:1 green:1 blue:1 alpha:1];
    XCTAssertEqualObjects([color name], @"white", @"white");
}

- (void)testPrimaryColorNames
{
    NSDictionary *expected = @{@"red": [UIColor colorWithRed:1 green:0 blue:0 alpha:1],
                               @"green": [UIColor colorWithRed:0 green:1 blue:0 alpha:1],
                               @"blue": [UIColor colorWithRed:0 green:0 blue:1 alpha:1],
                               @"yellow": [UIColor colorWithRed:1 green:1 blue:0 alpha:1],
                               @"black": [UIColor colorWithRed:0 green:0 blue:0 alpha:1]};
    for (NSString *name in expected) {
        XCTAssertEqualObjects([expected[name] name], name);
    }
    XCTAssertEqualObjects([[UIColor redColor] name], @"red");
    NSDictionary *redChances = [[UIColor redColor] likelyNames];
    XCTAssertGreaterThan([redChances[@"red"] doubleValue], [redChances[@"orange"] doubleValue]);
    XCTAssertEqualObjects([[UIColor colorWithRed:.95 green:.05 blue:.05 alpha:1] name], @"red");
    XCTAssertEqualObjects([[UIColor colorWithRed:1 green:.5 blue:0 alpha:1] name], @"orange");
    XCTAssertEqualObjects([[UIColor colorWithRed:.5 green:0 blue:.5 alpha:1] name], @"purple");
    XCTAssertEqualObjects([[UIColor colorWithRed:0 green:.125 blue:0 alpha:1] name], @"green");
    XCTAssertEqualObjects([[UIColor colorWithRed:1/255.0 green:0 blue:0 alpha:1] name], @"black");
    XCTAssertEqualObjects([[UIColor colorWithRed:1 green:254/255.0 blue:1 alpha:1] name], @"white");
}

@end
