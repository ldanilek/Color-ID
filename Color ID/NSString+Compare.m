//
//  NSString+Compare.m
//  Color ID
//
//  Created by Lee Danilek on 6/23/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "NSString+Compare.h"

@implementation NSString (Compare)

- (unsigned int)proximityToString:(NSString *)otherString {
    NSString *string = self;
    int proximity = 0;
    if ([string isEqualToString:otherString]) {
        proximity=1000;
    }
    if ([[string lowercaseString] isEqualToString:[otherString lowercaseString]]) {
        proximity+=500;
    }
    if ([string rangeOfString:otherString].length) {
        proximity+=20;
    }
    if ([[string lowercaseString] rangeOfString:[otherString lowercaseString]].length) {
        proximity+=20;
    }
    if ([otherString rangeOfString:string].length) {
        proximity+=20;
    }
    if ([[otherString lowercaseString] rangeOfString:[string lowercaseString]].length) {
        proximity+=20;
    }
    if (string.length==otherString.length) {
        proximity+=2;
    }
    int difference = (int)(string.length-otherString.length);
    if (difference<0) difference*=-1;
    int differenceGood = 30-difference*3;
    if (differenceGood<0) differenceGood=0;
    proximity+=differenceGood;
    for (int letterIndex=0; letterIndex<string.length; letterIndex++) {
        NSString *letter = [string substringWithRange:NSMakeRange(letterIndex, 1)];
        if ([[otherString lowercaseString] rangeOfString:[letter lowercaseString]].length) {
            proximity+=4;
        }
    }
    for (int letterIndex=0; letterIndex<otherString.length; letterIndex++) {
        NSString *letter = [otherString substringWithRange:NSMakeRange(letterIndex, 1)];
        if ([[string lowercaseString] rangeOfString:[letter lowercaseString]].length) {
            proximity+=4;
        }
    }
    if ([[string lowercaseString] hasPrefix:[otherString lowercaseString]]) {
        proximity+=15;
    }
    if ([[otherString lowercaseString] hasPrefix:[string lowercaseString]]) {
        proximity+=15;
    }
    if ([[string lowercaseString] hasSuffix:[otherString lowercaseString]]) {
        proximity+=4;
    }
    if ([[otherString lowercaseString] hasSuffix:[string lowercaseString]]) {
        proximity+=4;
    }
    return proximity;
}

@end
