//
//  UIColor+Naming.h
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//



@interface UIColor (Naming)

+ (UIColor *)colorNamed:(NSString *)name;
+ (NSDictionary *)searchColors;
- (BOOL)dark;
- (UIColor *)oppositeColor;
- (BOOL)blendsInWith:(UIColor *)other;
- (NSDictionary *)likelyNames; // key is name string. object is percentage number
- (NSString *)name;
+ (UIColor *)closestColorToName:(NSString *)name;
- (void)getCustomHue:(CGFloat *)hue saturation:(CGFloat *)saturation lightness:(CGFloat *)lightness;

@end
