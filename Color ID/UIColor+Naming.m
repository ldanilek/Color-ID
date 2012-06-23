//
//  UIColor+Naming.m
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "UIColor+Naming.h"

@implementation UIColor (Naming)

- (BOOL)blendsInWith:(UIColor *)other {
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    CGFloat otherRed;
    CGFloat otherGreen;
    CGFloat otherBlue;
    [other getRed:&otherRed green:&otherGreen blue:&otherBlue alpha:NULL];
    BOOL(^close)(double,double) = ^(double one, double other) {
        double difference = one-other;
        if (difference<0) {
            difference*=-1;
        }
        return (BOOL)(difference<.05);
    };
    return close(red,otherRed)&&close(green, otherGreen)&&close(blue,otherBlue);
}

- (UIColor *)oppositeColor {
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    UIColor *opposite = [UIColor colorWithRed:1-red green:1-green blue:1-blue alpha:1];
    if ([self blendsInWith:opposite]) {
        opposite=[UIColor colorWithRed:1 green:1 blue:1 alpha:1];
    }
    return opposite;
}

- (BOOL)dark {
    return [self brightness]<.5;
}

- (double)brightness {
    CGFloat brightness;
    [self getHue:NULL saturation:NULL brightness:&brightness alpha:NULL];
    return (double)brightness;
}

+ (UIColor *)colorNamed:(NSString *)name {
    NSArray *coded = [[self searchColors] objectForKey:name];
    return [UIColor colorWithRed:[[coded objectAtIndex:0] doubleValue] green:[[coded objectAtIndex:1] doubleValue] blue:[[coded objectAtIndex:2] doubleValue] alpha:1];
}

+ (NSDictionary *)searchColors
{
    NSDictionary *colorDictionary = nil;
    colorDictionary = [NSDictionary dictionaryWithObjectsAndKeys:[self colorRed:1 green:1 blue:1], @"white", [self colorRed:0 green:0 blue:1], @"blue", [self colorRed:1 green:0 blue:0], @"red", [self colorRed:0 green:1 blue:0], @"green", [self colorRed:1 green:1 blue:0], @"yellow", [self colorRed:0 green:1 blue:1], @"cyan", [self colorRed:1 green:0 blue:1], @"magenta", [self colorRed:0 green:0 blue:0], @"black", [self colorRed:127 green:0 blue:127], @"purple", [self colorRed:153 green:102 blue:51], @"brown", [self colorRed:255 green:127 blue:0], @"orange", [self colorRed:.5 green:.5 blue:.5], @"gray", [self colorRed:205 green:55 blue:0], @"orange-red", [self colorRed:205 green:112 blue:84], @"salmon", [self colorRed:238 green:180 blue:34], @"goldenrod", [self colorRed:102 green:205 blue:170], @"aquamarine", [self colorRed:67 green:205 blue:128], @"sea green", [self colorRed:0 green:195 blue:205], @"turquoise", [self colorRed:159 green:182 blue:205], @"slate gray", [self colorRed:0 green:0 blue:68], @"navy blue", [self colorRed:255 green:255 blue:240], @"Ivory", [self colorRed:135 green:206 blue:235], @"sky blue", [self colorRed:175 green:255 blue:47], @"green yellow", [self colorRed:154 green:205 blue:50], @"yellow green", [self colorRed:50 green:205 blue:50], @"lime green", [self colorRed:0 green:250 blue:154], @"spring green", [self colorRed:127 green:255 blue:0], @"chartreuse", [self colorRed:34 green:139 blue:34], @"forest green", [self colorRed:240 green:230 blue:140], @"khaki", [self colorRed:255 green:215 blue:0], @"gold", [self colorRed:210 green:180 blue:140], @"tan", [self colorRed:210 green:105 blue:30], @"chocolate", [self colorRed:255 green:99 blue:71], @"tomato", [self colorRed:255 green:127 blue:80], @"coral", [self colorRed:205 green:145 blue:158], @"pink", [self colorRed:148 green:0 blue:211], @"violet", [self colorRed:162 green:205 blue:90], @"olive green", [self colorRed:238 green:121 blue:66], @"sienna", [self colorRed:238 green:44 blue:44], @"firebrick", [self colorRed:180 green:82 blue:205], @"orchid", [self colorRed:205 green:181 blue:205], @"thistle", [self colorRed:245 green:245 blue:220], @"beige", [self colorRed:230 green:230 blue:80], @"lavender", [self colorRed:0 green:128 blue:128], @"teal", [self colorRed:128 green:0 blue:64], @"maroon", [self colorRed:255 green:000 blue:128], @"strawberry", [self colorRed:255 green:204 blue:102], @"cantaloupe", [self colorRed:255 green:255 blue:102], @"banana", [self colorRed:128 green:0 blue:0], @"cayenne", nil];
    return colorDictionary;
}

+ (NSArray *)colorRed:(double)red green:(double)green blue:(double)blue
{
    if ((red>1)||(green>1)||(blue>1)) {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red/255], [NSNumber numberWithDouble:green/255], [NSNumber numberWithDouble:blue/255], nil];
    } else {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red], [NSNumber numberWithDouble:green], [NSNumber numberWithDouble:blue], nil];
    }
}


@end
