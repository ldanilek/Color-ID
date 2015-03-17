//
//  UIColor+Naming.m
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "UIColor+Naming.h"

typedef NSString *(^Hypothesis)(float red, float green, float blue);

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

+ (BOOL)colorBlind
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"ColorBlind"] boolValue];
}

+ (Hypothesis)finalHypothesis {
    static Hypothesis finalHypothesis=nil;
    if (!finalHypothesis) {
        NSDictionary *colorData = [NSDictionary dictionaryWithContentsOfFile:[[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:@"OutputWeights.xml"]];
        NSArray *storedWeights = colorData[@"weights"];
        NSArray *colorsEncoded = colorData[@"colors"];
        int maxColorCode = (int)colorsEncoded.count-1;
        
        float *weights = malloc(sizeof(float)*4*(maxColorCode+1));
        float *toAddTo=weights;
        for (NSArray *storedWeight in storedWeights) {
            toAddTo[0]=[storedWeight[0] floatValue];
            toAddTo[1]=[storedWeight[1] floatValue];
            toAddTo[2]=[storedWeight[2] floatValue];
            toAddTo[3]=[storedWeight[3] floatValue];
            toAddTo+=4;
        }
        
        finalHypothesis = ^NSString *(float red, float green, float blue) {
            int colorCode=0;
            float colorCodeProbability = 0;
            float x[4] = {1., red, green, blue};
            for (int possibleColorCode=0; possibleColorCode<=maxColorCode; possibleColorCode++) {
                //find probability of possibleColorCode
                float *weightsForColor = weights+possibleColorCode*4;
                float s = 0;
                for (int i=0; i<4; i++) {
                    s+=weightsForColor[i]*x[i];
                }
                float eToTheS = expf(s);
                float probability = eToTheS/(1+eToTheS);
                if (probability>colorCodeProbability) {
                    colorCodeProbability=probability;
                    colorCode = possibleColorCode;
                }
            }
            
            return colorsEncoded[colorCode];
        };
    }
    return finalHypothesis;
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
    newColorOrAdditionalColorForName(@"orange", .81,.37,.07);
    newColorOrAdditionalColorForName(@"orange", .83, .41, .11);
    newColorOrAdditionalColorForName(@"orange", .84, .41, .11);
    newColorOrAdditionalColorForName(@"orange", .84, .41, .12);
    newColorOrAdditionalColorForName(@"orange", .81, .38, .12);
    newColorOrAdditionalColorForName(@"orange", .83, .41, .12);
    newColorOrAdditionalColorForName(@"rose", .48, .21, .21);
    newColorOrAdditionalColorForName(@"wood", .74, .52, .36);
    return [NSDictionary dictionaryWithObjects:names forKeys:colors];
}

+ (NSDictionary *)exoticColors {
    NSMutableDictionary *colorDictionary = [[NSDictionary dictionaryWithObjectsAndKeys: [self colorRed:1 green:1 blue:0], @"yellow", [self colorRed:0 green:1 blue:1], @"cyan", [self colorRed:1 green:0 blue:1], @"magenta", [self colorRed:127 green:0 blue:127], @"purple", [self colorRed:153 green:102 blue:51], @"brown", [self colorRed:255 green:127 blue:0], @"orange", [self colorRed:205 green:55 blue:0], @"orange-red", [self colorRed:205 green:112 blue:84], @"salmon", [self colorRed:238 green:180 blue:34], @"goldenrod", [self colorRed:102 green:205 blue:170], @"aquamarine", [self colorRed:67 green:205 blue:128], @"sea green", [self colorRed:0 green:195 blue:205], @"turquoise", [self colorRed:159 green:182 blue:205], @"slate gray", [self colorRed:255 green:255 blue:240], @"ivory", [self colorRed:135 green:206 blue:235], @"sky blue", [self colorRed:175 green:255 blue:47], @"green yellow", [self colorRed:154 green:205 blue:50], @"yellow green", [self colorRed:50 green:205 blue:50], @"lime green", [self colorRed:0 green:250 blue:154], @"spring green", [self colorRed:127 green:255 blue:0], @"chartreuse", [self colorRed:34 green:139 blue:34], @"forest green", [self colorRed:240 green:230 blue:140], @"khaki", [self colorRed:255 green:215 blue:0], @"gold", [self colorRed:210 green:180 blue:140], @"tan", /*[self colorRed:210 green:105 blue:30], @"chocolate",*/ [self colorRed:255 green:99 blue:71], @"tomato", [self colorRed:255 green:127 blue:80], @"coral", [self colorRed:205 green:145 blue:158], @"pink", [self colorRed:148 green:0 blue:211], @"violet", [self colorRed:162 green:205 blue:90], @"olive green", [self colorRed:238 green:121 blue:66], @"sienna", [self colorRed:238 green:44 blue:44], @"firebrick", [self colorRed:180 green:82 blue:205], @"orchid", [self colorRed:205 green:181 blue:205], @"thistle", [self colorRed:245 green:245 blue:220], @"beige", [self colorRed:191 green:148 blue:228], @"lavender", [self colorRed:0 green:128 blue:128], @"teal", [self colorRed:128 green:0 blue:64], @"maroon", [self colorRed:255 green:000 blue:128], @"strawberry", [self colorRed:255 green:204 blue:102], @"cantaloupe", [self colorRed:255 green:255 blue:102], @"banana", [self colorRed:128 green:0 blue:0], @"cayenne", [self colorRed:.74 green:.58 blue:.57], @"dirt", nil] mutableCopy];
    /*void(^addColor)(NSString *name, double, double, double) = ^(NSString *name, double red, double green, double blue) {
        [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:name];
    };*/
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
        addColor(@"green", .44, .96, .42);
        addColor(@"green", .6,.96,.16);
        addColor(@"green", .58, .96, .32);
        addColor(@"green", .44, .96, .41);
        addColor(@"green", .41, .97, .17);
        addColor(@"green", .41, .96, .34);
        addColor(@"green", .56, .96, .14);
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
    return ((firstdifference<GRAY)&&(seconddifference<GRAY)&&(thirddifference<GRAY));
}
/*
 //people can probably figure out the lightness or darkness of a color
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
}*/

- (NSDictionary *)grayColor {
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    double average = (red+green+blue)/3.0;
    NSString *name = @"gray";
    NSArray *color = [UIColor colorRed:average green:average blue:average];
    NSDictionary *gray = [NSDictionary dictionaryWithObject:name forKey:color];
    return gray;
}

#define MACHINE_LEARNING

- (NSString *)name
{
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    //normalize color values so they range from -1 to 1
    red = red*2-1;
    green = green*2-1;
    blue = blue*2-1;

    NSString *name = @"Unknown";
    
    NSDictionary *learningResults = [NSDictionary dictionaryWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"ColorResults" ofType:@"plist"]];
    double highestChance = 0;
    for (NSString *possibleName in learningResults) {
        NSArray *theta = learningResults[possibleName];
        double t0 = [theta[0] doubleValue];
        double t1 = [theta[1] doubleValue];
        double t2 = [theta[2] doubleValue];
        double t3 = [theta[3] doubleValue];
        double chance = 1.0/(1.0+exp(-1*(t0 + t1*red + t2*green + t3*blue)));
        if (chance>highestChance) {
            highestChance = chance;
            name = possibleName;
        }
    }
    return name;
    
    //saved only for historical reasons
    /*
#ifdef MACHINE_LEARNING
    Hypothesis finalHypothesis = [self.class finalHypothesis];
    name=finalHypothesis(red, green, blue);
#else

    double compare = 0;
    NSMutableDictionary *colors = [NSMutableDictionary dictionaryWithDictionary:[self.class colors]];
    NSDictionary *gray = [self grayColor];
    if (![[colors allKeys] containsObject:[[gray allKeys] lastObject]]) {//if gray is not duplicate
        [colors addEntriesFromDictionary:[self grayColor]];
    }
    
    
    for (NSArray *color in colors) {
        NSString *colorName = [colors objectForKey:color];
        double redColor = [[color objectAtIndex:0] doubleValue];
        double greenColor = [[color objectAtIndex:1] doubleValue];
        double blueColor = [[color objectAtIndex:2] doubleValue];

        int probability = [self.class close:redColor to:red]+[self.class close:greenColor to:green]+[self.class close:blueColor to:blue];
        if ([colorName isEqualToString:@"white"]) {
            NSLog(@"White is %@", color);
        }
        if (probability>compare) {
            compare=probability;
            
            name=colorName;
        } else if (probability==compare) {//if the same
            if ([name rangeOfString:@"gray"].length) {//only if name is gray is alternative better
                name=colorName;
            }
        }
    }
#endif
    return name;
     */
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
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red/255.0], [NSNumber numberWithDouble:green/255.0], [NSNumber numberWithDouble:blue/255.0], nil];
    } else {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red], [NSNumber numberWithDouble:green], [NSNumber numberWithDouble:blue], nil];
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
