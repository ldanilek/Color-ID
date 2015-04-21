//
//  UIColor+Naming.h
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ColorPlistLoader.h"

@interface UIColor (Naming) <PlistLoaderDelegate>

+ (UIColor *)colorNamed:(NSString *)name;
+ (NSDictionary *)searchColors;
- (BOOL)dark;
- (NSDictionary *)likelyNames; // key is name string. object is percentage number
- (NSString *)name;
+ (UIColor *)closestColorToName:(NSString *)name;
- (void)getCustomHue:(double *)hue saturation:(double *)saturation lightness:(double *)lightness;

// want to be a able to go directly from rgb values to color name.
+ (NSString *)nameForRed:(double)r green:(double)g blue:(double)b;

@end
