//
//  UIColor+Naming.m
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "UIColor+Naming.h"

#import "NSString+Compare.h"

@implementation UIColor (Naming)

+ (int)close:(double)number to:(double)othernumber//returns probability 0-100
{
    double subtraction = number-othernumber;
    double positiveSubtraction = subtraction;
    if (subtraction<0) positiveSubtraction*=-1;
    //positiveSubtraction*=CLOSENESS;
    if (positiveSubtraction==0) {
        return 100;
    }
    //positiveSubtraction from 0 to 1
    //0 difference = 100% f(0)=100
    //1 difference = 0%   f(1)=0
    double difference = positiveSubtraction*positiveSubtraction*positiveSubtraction;
    double percent = 100.0-100.0*difference;
    
    if (percent>100) percent=100;
    return percent;
}

+ (BOOL)colorBlind
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"ColorBlind"] boolValue];
}

+ (NSDictionary *)exoticColorsIdentifying {
    NSDictionary *colorDictionary = [self exoticColors];
    NSMutableArray *names = [[colorDictionary allKeys] mutableCopy];//ordered?
    NSMutableArray *colors = [[colorDictionary allValues] mutableCopy];//ordered?
    void(^newColorOrAdditionalColorForName)(NSString *name, double red, double green, double blue) = ^(NSString *name, double red, double green, double blue) {
        [names addObject:name];
        [colors addObject:[self colorRed:red green:green blue:blue]];
    };
    newColorOrAdditionalColorForName(@"light yellow",1,.97,.52);
    newColorOrAdditionalColorForName(@"powder blue",.69,.83,1);
    newColorOrAdditionalColorForName(@"beige", .69,.67,.5);
    newColorOrAdditionalColorForName(@"malachite", 11,221,119);
    newColorOrAdditionalColorForName(@"mustard", .65,.7,.08);
    newColorOrAdditionalColorForName(@"peach", 1,.7,.58);
    newColorOrAdditionalColorForName(@"chocolate",.48,.23,.15);
    newColorOrAdditionalColorForName(@"off-white", 1,.81,.83);
    newColorOrAdditionalColorForName(@"pink", 1,.3,.51);
    newColorOrAdditionalColorForName(@"white chocolate", 1,.72,.67);
    newColorOrAdditionalColorForName(@"pastel green", 119,221,119);
    newColorOrAdditionalColorForName(@"navy blue", 0,0,.1);
    newColorOrAdditionalColorForName(@"pink", 1, .47, .73);
    newColorOrAdditionalColorForName(@"blue", 0,.21,1);
    newColorOrAdditionalColorForName(@"baby blue", .8,.8,1);
    newColorOrAdditionalColorForName(@"peach", 1,.34,.39);
    newColorOrAdditionalColorForName(@"olive green", .5,.64,.27);
    newColorOrAdditionalColorForName(@"orange", .88, .44, .17);
    newColorOrAdditionalColorForName(@"green", .34, .53, .1);
    newColorOrAdditionalColorForName(@"white", 1, 1, 1);
    newColorOrAdditionalColorForName(@"red", 1,0,0);
    newColorOrAdditionalColorForName(@"green", 0, 1, 0);
    newColorOrAdditionalColorForName(@"blue", 0, 0, 1);
    newColorOrAdditionalColorForName(@"black", 0, 0, 0);
    newColorOrAdditionalColorForName(@"brown", .24, .18, .13);
    return [NSDictionary dictionaryWithObjects:names forKeys:colors];
}

+ (NSDictionary *)exoticColors {
    NSMutableDictionary *colorDictionary = [[NSDictionary dictionaryWithObjectsAndKeys: [self colorRed:1 green:1 blue:0], @"yellow", [self colorRed:0 green:1 blue:1], @"cyan", [self colorRed:1 green:0 blue:1], @"magenta", [self colorRed:127 green:0 blue:127], @"purple", [self colorRed:153 green:102 blue:51], @"brown", [self colorRed:255 green:127 blue:0], @"orange", [self colorRed:205 green:55 blue:0], @"orange-red", [self colorRed:205 green:112 blue:84], @"salmon", [self colorRed:238 green:180 blue:34], @"goldenrod", [self colorRed:102 green:205 blue:170], @"aquamarine", [self colorRed:67 green:205 blue:128], @"sea green", [self colorRed:0 green:195 blue:205], @"turquoise", [self colorRed:159 green:182 blue:205], @"slate gray", [self colorRed:255 green:255 blue:240], @"ivory", [self colorRed:135 green:206 blue:235], @"sky blue", [self colorRed:175 green:255 blue:47], @"green yellow", [self colorRed:154 green:205 blue:50], @"yellow green", [self colorRed:50 green:205 blue:50], @"lime green", [self colorRed:0 green:250 blue:154], @"spring green", [self colorRed:127 green:255 blue:0], @"chartreuse", [self colorRed:34 green:139 blue:34], @"forest green", [self colorRed:240 green:230 blue:140], @"khaki", [self colorRed:255 green:215 blue:0], @"gold", [self colorRed:210 green:180 blue:140], @"tan", [self colorRed:210 green:105 blue:30], @"chocolate", [self colorRed:255 green:99 blue:71], @"tomato", [self colorRed:255 green:127 blue:80], @"coral", [self colorRed:205 green:145 blue:158], @"pink", [self colorRed:148 green:0 blue:211], @"violet", [self colorRed:162 green:205 blue:90], @"olive green", [self colorRed:238 green:121 blue:66], @"sienna", [self colorRed:238 green:44 blue:44], @"firebrick", [self colorRed:180 green:82 blue:205], @"orchid", [self colorRed:205 green:181 blue:205], @"thistle", [self colorRed:245 green:245 blue:220], @"beige", [self colorRed:191 green:148 blue:228], @"lavender", [self colorRed:0 green:128 blue:128], @"teal", [self colorRed:128 green:0 blue:64], @"maroon", [self colorRed:255 green:000 blue:128], @"strawberry", [self colorRed:255 green:204 blue:102], @"cantaloupe", [self colorRed:255 green:255 blue:102], @"banana", [self colorRed:128 green:0 blue:0], @"cayenne", [self colorRed:.74 green:.58 blue:.57], @"dirt", nil] mutableCopy];
    void(^addColor)(NSString *name, double, double, double) = ^(NSString *name, double red, double green, double blue) {
        [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:name];
    };
    addColor(@"puce", 204,136,153);
    return colorDictionary;
}

+ (NSDictionary *)colors//highestBrightness, for identifying
{//arrays red, green, blue
    NSMutableDictionary *colorDictionary = [NSMutableDictionary dictionary];
    void(^addColor)(NSString *,double,double,double) = ^(NSString *colorName, double red, double green, double blue) {
        [colorDictionary setObject:colorName forKey:[self colorRed:red green:green blue:blue]];
    };
    if ([self colorBlind]) {
        addColor(@"yellow",1,1,0);
        addColor(@"cyan",0,1,1);
        addColor(@"magenta",1,0,1);
        addColor(@"purple",127,0,127);
        addColor(@"brown",153,102,51);
        addColor(@"orange",255,127,0);
        addColor(@"pink", 1,.39,.78);
        addColor(@"orange-red",205,55,0);
        addColor(@"turquoise",0,195,205);
        addColor(@"tan", .4, .96, .52);
        addColor(@"yellow", .56, .96, .14);
        addColor(@"blue", 0, 0, 1);
        addColor(@"red", 1, 0, 0);
        addColor(@"red", .9, .14, .13);
        addColor(@"pink", .9, .18, .48);
        addColor(@"green", 0, 1, 0);
        addColor(@"white", 1,1,1);
        addColor(@"black", 0,0,0);
        addColor(@"green", .47, .96, .36);
        addColor(@"orange", .83, .4, .12);
        addColor(@"green", .32, .53, .1);
    } else {
        colorDictionary=[[self exoticColorsIdentifying] mutableCopy];
    }
    return [colorDictionary copy];
    
}

#define GRAY .1

+ (BOOL)gray:(double)red color:(double)green values:(double)blue
{
    double firstdifference = green-red;
    double seconddifference = blue-red;
    double thirddifference = blue-green;
    if (firstdifference<0) firstdifference*=-1;
    if (seconddifference<0) seconddifference*=-1;
    if (thirddifference<0) thirddifference*=-1;
    return ((thirddifference<GRAY)&&(seconddifference<GRAY)&&(thirddifference<GRAY));
}

+ (NSString *)darkness:(double)number//for primaries
{
    if (number<.3) return @"very dark ";
    else if (number<.5) return @"dark ";
    else if (number<.8) return @"";
    else return @"light ";
}

+ (NSString *)darkOrLight:(double)number//changed specific color, input change from specific
{
    if (number<-.6) return @"very dark ";
    else if (number<-.2) return @"dark ";
    else if (number<.2) return @"";
    else if (number<.6) return @"light ";
    else return @"very light ";
}

+ (NSString *)grayShade:(double)number//changed specific color, input change from specific
{
    if (number<.2) return @"very dark ";
    else if (number<.4) return @"dark ";
    else if (number<.6) return @"";
    else if (number<.8) return @"light ";
    else return @"very light ";
}

#define LIGHT_DARK_SHIFT 0
#define RED_GREEN_BLUE_NAMES 0

- (NSString *)name
{
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    NSString *name = @"Unknown";
#if RED_GREEN_BLUE_NAMES
    if (red<.2){
        if (green<.2) {
            if (blue<.2) {
                return @"black";
            } else {
                return [[self.class darkness:blue] stringByAppendingString:@"blue"];
            }
        } else {
            if (blue<.2) return [[self.class darkness:green] stringByAppendingString:@"green"];
        }
    } else {
        if ((green<.2)&&(blue<.2)) return [[self.class darkness:red] stringByAppendingString:@"red"];
    }
    
    if ((red>.85)&&(green>.85)&&(blue>.85)) return @"white";
#endif
    if ([self.class gray:red color:green values:blue]) {
        return [[self.class grayShade:red] stringByAppendingString:@"gray"];
    }
    
    double compare = 0;
    NSDictionary *colors = [NSDictionary dictionaryWithDictionary:[self.class colors]];
    
    for (NSArray *color in colors) {
        NSString *colorName = [colors objectForKey:color];
        double redColor = [[color objectAtIndex:0] doubleValue];
        double greenColor = [[color objectAtIndex:1] doubleValue];
        double blueColor = [[color objectAtIndex:2] doubleValue];
#if LIGHT_DARK_SHIFT
        double (^average)(double, double, double)=^(double one, double two, double three) {
            return (one+two+three)/3;
        };
        double change = 0;
        while (average(redColor, greenColor, blueColor)>average(red, green, blue)) {
            redColor-=.01;
            greenColor-=.01;
            blueColor-=.01;
            change-=.01;
        }
        while (average(redColor, greenColor, blueColor)<average(red, green, blue)) {
            redColor+=.01;
            greenColor+=.01;
            blueColor+=.01;
            change+=.01;
        }
#endif
        int probability = [self.class close:redColor to:red]+[self.class close:greenColor to:green]+[self.class close:blueColor to:blue];
        if (probability>compare) {
            compare=probability;
#if LIGHT_DARK_SHIFT
            name=[[self.class darkOrLight:change] stringByAppendingString:colorName];
#else
            name=colorName;
#endif
        }
    }
    return name;
}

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
    if (coded) {
        return [UIColor colorWithRed:[[coded objectAtIndex:0] doubleValue] green:[[coded objectAtIndex:1] doubleValue] blue:[[coded objectAtIndex:2] doubleValue] alpha:1];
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
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red/255], [NSNumber numberWithDouble:green/255], [NSNumber numberWithDouble:blue/255], nil];
    } else {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red], [NSNumber numberWithDouble:green], [NSNumber numberWithDouble:blue], nil];
    }
}

+ (UIColor *)closestColorToName:(NSString *)name {
    UIColor *color = [self colorNamed:name];
    int highestProximity = -1;
    NSString *bestName = name;
    for (NSString *colorName in [[self searchColors] allKeys]) {
        int proximity = [colorName proximityToString:name];
        if (proximity>highestProximity) {
            highestProximity=proximity;
            color=[self colorNamed:colorName];
            bestName=colorName;
        }
    }
    return color;
}

@end
