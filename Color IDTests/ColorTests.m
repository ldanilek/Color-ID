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

@end
