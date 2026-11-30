//
//  UIColor+Naming.m
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "UIColor+Naming.h"

typedef CGFloat(^ChanceCalculator)(CGFloat *features);

#import "NSString+Compare.h"

@implementation UIColor (Naming)

+ (int)close:(double)number to:(double)othernumber//returns probability 0-100
{
    double subtraction = number-othernumber;
    double positiveSubtraction = subtraction;
    if (subtraction<0) positiveSubtraction*=-1;
    //positiveSubtraction*=CLOSENESS;
    if (positiveSubtraction<.01) {
        return 100;
    }
    //positiveSubtraction from 0 to 1
    //0 difference = 100% f(0)=100
    //1 difference = 0%   f(1)=0
    double difference = positiveSubtraction;
    double percent = 100.0-100.0*difference;
    
    if (percent>100) percent=100;
    return percent;
}

+ (NSDictionary *)exoticColors {
    static NSDictionary *colors = nil;
    if (!colors) {
        NSMutableDictionary *colorDictionary = [[NSDictionary dictionaryWithObjectsAndKeys: [self colorRed:1 green:1 blue:0], @"yellow", [self colorRed:0 green:1 blue:1], @"cyan", [self colorRed:1 green:0 blue:1], @"magenta", [self colorRed:127 green:0 blue:127], @"purple", [self colorRed:153 green:102 blue:51], @"brown", [self colorRed:255 green:127 blue:0], @"orange", [self colorRed:205 green:55 blue:0], @"orange-red", [self colorRed:205 green:112 blue:84], @"salmon", [self colorRed:238 green:180 blue:34], @"goldenrod", [self colorRed:102 green:205 blue:170], @"aquamarine", [self colorRed:67 green:205 blue:128], @"sea green", [self colorRed:0 green:195 blue:205], @"turquoise", [self colorRed:159 green:182 blue:205], @"slate gray", [self colorRed:255 green:255 blue:240], @"ivory", [self colorRed:135 green:206 blue:235], @"sky blue", [self colorRed:175 green:255 blue:47], @"green yellow", [self colorRed:154 green:205 blue:50], @"yellow green", [self colorRed:50 green:205 blue:50], @"lime green", [self colorRed:0 green:250 blue:154], @"spring green", [self colorRed:127 green:255 blue:0], @"chartreuse", [self colorRed:34 green:139 blue:34], @"forest green", [self colorRed:240 green:230 blue:140], @"khaki", [self colorRed:255 green:215 blue:0], @"gold", [self colorRed:210 green:180 blue:140], @"tan", /*[self colorRed:210 green:105 blue:30], @"chocolate",*/ [self colorRed:255 green:99 blue:71], @"tomato", [self colorRed:255 green:127 blue:80], @"coral", [self colorRed:205 green:145 blue:158], @"pink", [self colorRed:148 green:0 blue:211], @"violet", [self colorRed:162 green:205 blue:90], @"olive green", [self colorRed:238 green:121 blue:66], @"sienna", [self colorRed:238 green:44 blue:44], @"firebrick", [self colorRed:180 green:82 blue:205], @"orchid", [self colorRed:205 green:181 blue:205], @"thistle", [self colorRed:245 green:245 blue:220], @"beige", [self colorRed:191 green:148 blue:228], @"lavender", [self colorRed:0 green:128 blue:128], @"teal", [self colorRed:128 green:0 blue:64], @"maroon", [self colorRed:255 green:000 blue:128], @"strawberry", [self colorRed:255 green:204 blue:102], @"cantaloupe", [self colorRed:255 green:255 blue:102], @"banana", [self colorRed:128 green:0 blue:0], @"cayenne", [self colorRed:.74 green:.58 blue:.57], @"dirt", nil] mutableCopy];
        void(^addColor)(NSString *name, double, double, double) = ^(NSString *name, double red, double green, double blue) {
            [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:name];
        };
        void(^addHexColor)(NSString *name, NSString *hex) = ^(NSString *name, NSString *hex) {
#define HEX_VALS @[@"0", @"1", @"2", @"3", @"4", @"5", @"6", @"7", @"8", @"9", @"A", @"B", @"C", @"D", @"E", @"F"]
            NSUInteger red = [HEX_VALS indexOfObject:[hex substringWithRange:NSMakeRange(0, 1)]]*16+[HEX_VALS indexOfObject:[hex substringWithRange:NSMakeRange(1, 1)]];
            NSUInteger green = [HEX_VALS indexOfObject:[hex substringWithRange:NSMakeRange(2, 1)]]*16+[HEX_VALS indexOfObject:[hex substringWithRange:NSMakeRange(3, 1)]];
            NSUInteger blue = [HEX_VALS indexOfObject:[hex substringWithRange:NSMakeRange(4, 1)]]*16+[HEX_VALS indexOfObject:[hex substringWithRange:NSMakeRange(5, 1)]];
            [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:name];
        };
        addColor(@"puce", 204, 136, 153);
        addColor(@"crimson", 220, 20, 60);
        addColor(@"indigo", 75, 0, 130);
        addHexColor(@"lavender", @"E6E6FA");
        addHexColor(@"royal blue", @"4169E1");
        addHexColor(@"navy", @"000080");
        colors = [colorDictionary copy];
    }
    return colors;
}

// The learned model misnames saturated reds (pure red scores "orange") and near-neutral
// pixels (#010000 scores "red"), so colors very close to a reference color take that name.
// Black and white use a tighter radius so dark and pale tints still reach the model.
#define REFERENCE_COLOR_DISTANCE (0.15)
#define NEUTRAL_REFERENCE_DISTANCE (0.05)

- (NSString *)referenceColorName
{
    static NSDictionary *references = nil;
    if (!references) {
        references = @{@"red": @[@1, @0, @0, @REFERENCE_COLOR_DISTANCE],
                       @"green": @[@0, @1, @0, @REFERENCE_COLOR_DISTANCE],
                       @"blue": @[@0, @0, @1, @REFERENCE_COLOR_DISTANCE],
                       @"yellow": @[@1, @1, @0, @REFERENCE_COLOR_DISTANCE],
                       @"black": @[@0, @0, @0, @NEUTRAL_REFERENCE_DISTANCE],
                       @"white": @[@1, @1, @1, @NEUTRAL_REFERENCE_DISTANCE]};
    }
    CGFloat r, g, b;
    if (![self getRed:&r green:&g blue:&b alpha:NULL]) return nil;
    NSString *closest = nil;
    double closestDistance = INFINITY;
    for (NSString *referenceName in references) {
        NSArray *rgb = references[referenceName];
        double dr = r - [rgb[0] doubleValue], dg = g - [rgb[1] doubleValue], db = b - [rgb[2] doubleValue];
        double distance = sqrt(dr*dr + dg*dg + db*db);
        if (distance < [rgb[3] doubleValue] && distance < closestDistance) {
            closestDistance = distance;
            closest = referenceName;
        }
    }
    return closest;
}

- (NSString *)name
{
    NSString *name = @"Unknown";
    NSDictionary *names = [self likelyNames];
    double highestChance = 0;
    for (NSString *possibleName in names) {
        double chance = [names[possibleName] doubleValue];
        if (chance > highestChance) {
            highestChance = chance;
            name = possibleName;
        }
    }
    return name;
}

#define RESULTS_URL @"https://www.leedanilek.com/colorid_data/MLAresults.plist" // for getting online

static NSDictionary *dictionaryOfChanceCalculators = nil;

- (void)plistLoaderNamed:(NSString *)name updatedPlist:(NSDictionary *)plist
{
    dictionaryOfChanceCalculators = nil;
}

+ (NSDictionary *)learningResults
{
    static ColorPlistLoader *plistLoader = nil;
    if (!plistLoader) {
        plistLoader = [[ColorPlistLoader alloc] initWithName:@"ColorMachineLearnedResults" defaultName:@"MLAresults" url:RESULTS_URL delegate:[UIColor whiteColor]];
    }
    return plistLoader.plist;
}

#define FEATURE_COUNT (18)
#define THETA_SIZE (FEATURE_COUNT + 1)

// only loaded once. dictionary has string colorName as key and block (all doubles) (r, g, b, h, s, l) -> chance
+ (NSDictionary *)chanceCalculators {
    if (!dictionaryOfChanceCalculators) {
        NSLog(@"Reloading chance colors");
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        NSDictionary *learningResults = [self.class learningResults];
        for (NSString *possibleName in learningResults) {
            NSArray *theta = learningResults[possibleName];
            CGFloat *ts = malloc(sizeof(CGFloat) * THETA_SIZE);
            for (int i = 0; i < THETA_SIZE; i++) {
                ts[i] = [theta[i] floatValue];
            }
            ChanceCalculator chance = ^(CGFloat *f) {
                CGFloat sum = ts[0];
                for (int i = 0; i < FEATURE_COUNT; i++) {
                    sum += ts[i + 1] * f[i];
                }
                return (CGFloat)(1/(1+expf(-1*sum)));
            };
            dict[possibleName] = chance;
        }
        dictionaryOfChanceCalculators = [dict copy];
    }
    return dictionaryOfChanceCalculators;
}

- (NSDictionary *)likelyNames
{
    NSMutableDictionary *names = [NSMutableDictionary dictionary];
    
    CGFloat f[FEATURE_COUNT]; // features
    // pointer arithmetic!
    [self getRed:f green:f+1 blue:f+2 alpha:NULL];
    [self getHue:f+3 saturation:f+4 brightness:f+5 alpha:NULL];
    // quadratic features
    CGFloat r = f[0], g = f[1], b = f[2];
    f[6] = r*r;
    f[7] = r*g;
    f[8] = r*b;
    f[9] = g*g;
    f[10] = g*b;
    f[11] = b*b;
    // quadratic features in HSL space
    CGFloat h = f[3], s = f[4], l = f[5];
    f[12] = h*h;
    f[13] = h*s;
    f[14] = h*l;
    f[15] = s*s;
    f[16] = s*l;
    f[17] = l*l;

    NSDictionary *chanceCalculators = [self.class chanceCalculators];
    for (NSString *possibleName in chanceCalculators) {
        ChanceCalculator chanceCalculator = chanceCalculators[possibleName];
        CGFloat chance = chanceCalculator(f);
        names[possibleName] = @(chance);
    }
    NSString *reference = [self referenceColorName];
    if (reference) names[reference] = @1;
    return [names copy];
}

- (BOOL)dark {
    return self.brightness<.5;
}

- (CGFloat)brightness {
    CGFloat brightness;
    [self getHue:NULL saturation:NULL brightness:&brightness alpha:NULL];
    return brightness;
}

+ (UIColor *)colorNamed:(NSString *)name {
    NSArray *coded = [[self searchColors] objectForKey:name];
    if (coded) {
        return [UIColor colorWithRed:[coded[0] doubleValue] green:[coded[1] doubleValue] blue:[coded[2] doubleValue] alpha:1];
    } else {
        return nil;
    }
}

+ (NSDictionary *)searchColors
{
    NSMutableDictionary *colorDictionary = [[self exoticColors] mutableCopy];
    void(^addColor)(NSString *name, double red, double green, double blue) = ^(NSString *name, double red, double green, double blue) {
        [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:name];
    };
    addColor(@"white", 1,1,1);
    addColor(@"blue", 0,0,1);
    addColor(@"red", 1,0,0);
    addColor(@"green", 0,1,0);
    addColor(@"black", 0,0,0);
    return colorDictionary;
}

+ (NSArray *)colorRed:(double)red green:(double)green blue:(double)blue
{
    if ((red>1)||(green>1)||(blue>1)) {
        return @[@(red/255), @(green/255), @(blue/255)];
    } else {
        return @[@(red), @(green), @(blue)];
    }
}

+ (UIColor *)closestColorToName:(NSString *)name {
    UIColor *color = [self colorNamed:name];
    int highestProximity = -1;
    //NSString *bestName = name;
    for (NSString *colorName in [[self searchColors] allKeys]) {
        int proximity = [colorName proximityToString:name];
        if (proximity>highestProximity) {
            highestProximity=proximity;
            color=[self colorNamed:colorName];
            //bestName=colorName;
        }
    }
    return color;
}

@end
