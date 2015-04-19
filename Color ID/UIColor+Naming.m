//
//  UIColor+Naming.m
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "UIColor+Naming.h"

static void normalize(double *x) {
    *x = (*x)*2-1;
}

typedef double(^ChanceCalculator)(double r, double g, double b, double h, double s, double l);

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

+ (NSDictionary *)exoticColors {
    NSMutableDictionary *colorDictionary = [[NSDictionary dictionaryWithObjectsAndKeys: [self colorRed:1 green:1 blue:0], @"yellow", [self colorRed:0 green:1 blue:1], @"cyan", [self colorRed:1 green:0 blue:1], @"magenta", [self colorRed:127 green:0 blue:127], @"purple", [self colorRed:153 green:102 blue:51], @"brown", [self colorRed:255 green:127 blue:0], @"orange", [self colorRed:205 green:55 blue:0], @"orange-red", [self colorRed:205 green:112 blue:84], @"salmon", [self colorRed:238 green:180 blue:34], @"goldenrod", [self colorRed:102 green:205 blue:170], @"aquamarine", [self colorRed:67 green:205 blue:128], @"sea green", [self colorRed:0 green:195 blue:205], @"turquoise", [self colorRed:159 green:182 blue:205], @"slate gray", [self colorRed:255 green:255 blue:240], @"ivory", [self colorRed:135 green:206 blue:235], @"sky blue", [self colorRed:175 green:255 blue:47], @"green yellow", [self colorRed:154 green:205 blue:50], @"yellow green", [self colorRed:50 green:205 blue:50], @"lime green", [self colorRed:0 green:250 blue:154], @"spring green", [self colorRed:127 green:255 blue:0], @"chartreuse", [self colorRed:34 green:139 blue:34], @"forest green", [self colorRed:240 green:230 blue:140], @"khaki", [self colorRed:255 green:215 blue:0], @"gold", [self colorRed:210 green:180 blue:140], @"tan", /*[self colorRed:210 green:105 blue:30], @"chocolate",*/ [self colorRed:255 green:99 blue:71], @"tomato", [self colorRed:255 green:127 blue:80], @"coral", [self colorRed:205 green:145 blue:158], @"pink", [self colorRed:148 green:0 blue:211], @"violet", [self colorRed:162 green:205 blue:90], @"olive green", [self colorRed:238 green:121 blue:66], @"sienna", [self colorRed:238 green:44 blue:44], @"firebrick", [self colorRed:180 green:82 blue:205], @"orchid", [self colorRed:205 green:181 blue:205], @"thistle", [self colorRed:245 green:245 blue:220], @"beige", [self colorRed:191 green:148 blue:228], @"lavender", [self colorRed:0 green:128 blue:128], @"teal", [self colorRed:128 green:0 blue:64], @"maroon", [self colorRed:255 green:000 blue:128], @"strawberry", [self colorRed:255 green:204 blue:102], @"cantaloupe", [self colorRed:255 green:255 blue:102], @"banana", [self colorRed:128 green:0 blue:0], @"cayenne", [self colorRed:.74 green:.58 blue:.57], @"dirt", nil] mutableCopy];
    /*void(^addColor)(NSString *name, double, double, double) = ^(NSString *name, double red, double green, double blue) {
        [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:name];
    };*/
    return colorDictionary;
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

+ (void)getCustomHue:(double *)hue saturation: (double *)saturation lightness:(double *)lightness forRGB:(double)red :(double)green :(double)blue
{
    // find HSL values (same way as found in colornameframework)
    double alpha = (2*red-green-blue)/2;
    double beta = sqrt(3)*(green-blue)/2;
    *hue = (atan2(beta, alpha)+M_PI)/(2*M_PI);
    *saturation = sqrt(alpha*alpha + beta*beta);
    *lightness = MAX(MAX(red, green), blue)/2 + MIN(MIN(red, green), blue)/2;
}

- (void)getCustomHue:(double *)hue saturation:(double *)saturation lightness:(double *)lightness
{
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    [self.class getCustomHue:hue saturation:saturation lightness:lightness forRGB:red :green :blue];
}

#define RESULTS_FILE_NAME @"learningresults.plist"
#define RESULTS_URL @"http://leedanilek.com/colorid_data/ColorResults.plist"
#define RESULTS_UPDATE_KEY @"key for date when results should be updated"

static NSDictionary *dictionaryOfChanceCalculators = nil;

+ (NSDictionary *)learningResults
{
    static NSDictionary *results = nil;
    // since this static variable might be changed after the first time by asynchronous code, this function's return value could actually change.
    if (!results) {
        
        // asynchronously try to update or access the cache.
        [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
            
            NSDate *dateToUpdate = [[NSUserDefaults standardUserDefaults] objectForKey:RESULTS_UPDATE_KEY];
            // should reload cache
            NSString *pathToLocalFile = [(NSString *)NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:RESULTS_FILE_NAME];
            BOOL lookOnline = !dateToUpdate || [dateToUpdate timeIntervalSinceNow] < 0;
            if (lookOnline) {
                // update cache asynchronously
                
                NSLog(@"Updating cache");
                NSDictionary *internetResults = [NSDictionary dictionaryWithContentsOfURL:[NSURL URLWithString:RESULTS_URL]];
                if (internetResults) {
                    results = internetResults;
                    dictionaryOfChanceCalculators = nil;
                    NSLog(@"Downloading data succeeded");
                    NSLog(@"Online Data found: %@", results);
                    
                    // store cache file asynchronously
                    if ([results writeToFile:pathToLocalFile atomically:YES]) {
                        NSTimeInterval interval = 30;//60*60*24;
                        NSDate *expirationDate = [NSDate dateWithTimeIntervalSinceNow:interval]; // update every day
                        [[NSUserDefaults standardUserDefaults] setObject:expirationDate forKey:RESULTS_UPDATE_KEY];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        NSLog(@"Update cache succeeded. Cache expires %@", expirationDate);
                    }
                } else {
                    lookOnline = NO;
                    // might not be able to access internet
                    NSLog(@"Updating cache failed.");
                }
            }
            if (!lookOnline) {
                // load from the cache
                NSLog(@"Accessing local cache");
                NSDictionary *localResults = [NSDictionary dictionaryWithContentsOfFile:pathToLocalFile];
                if (localResults) {
                    dictionaryOfChanceCalculators = nil;
                    results = localResults;
                }
                NSLog(@"Cache Data found: %@", localResults);
                NSLog(@"Cache expires: %@", dateToUpdate);
            }
        }];
        
        // this is guarenteed to succeed (loading the project file), but there could be a better version online or in cache
        // this method should be as fast as possible, even the first time. don't want to load synchronously twice, so load a worse file that must exist first. then, try to load the better file from the cache.
        NSLog(@"Using project data");
        results = [NSDictionary dictionaryWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"ColorResults" ofType:@"plist"]];
        NSLog(@"Project data: %@", results);
    }
    return results;
}

// only loaded once. dictionary has string colorName as key and block (all doubles) (r, g, b, h, s, l) -> chance
+ (NSDictionary *)chanceCalculators {
    if (!dictionaryOfChanceCalculators) {
        NSLog(@"Reloading chance colors");
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        NSDictionary *learningResults = [self.class learningResults];
        for (NSString *possibleName in learningResults) {
            NSArray *theta = learningResults[possibleName];
            double t0 = [theta[0] doubleValue];
            double t1 = [theta[1] doubleValue];
            double t2 = [theta[2] doubleValue];
            double t3 = [theta[3] doubleValue];
            double t4 = [theta[4] doubleValue];
            double t5 = [theta[5] doubleValue];
            double t6 = [theta[6] doubleValue];
            ChanceCalculator chance = ^(double r, double g, double b, double h, double s, double l) {
                return 1.0/(1.0+exp(-1*(t0 + t1*r + t2*g + t3*b + t4*h + t5*s + t6*l)));
            };
            dict[possibleName] = chance;
        }
        dictionaryOfChanceCalculators = [dict copy];
    }
    return dictionaryOfChanceCalculators;
}

+ (NSString *)nameForRed:(double)r green:(double)g blue:(double)b
{
    double h,s,l;
    [self getCustomHue:&h saturation:&s lightness:&l forRGB:r :g :b];
    
    normalize(&r), normalize(&g), normalize(&b);
    normalize(&h), normalize(&s), normalize(&l);
    
    NSString *name = @"Unknown";
    double chanceForName = 0;
    NSDictionary *chances = [self chanceCalculators];
    for (NSString *possibleName in chances) {
        ChanceCalculator chance = chances[possibleName];
        double thisChance = chance(r, g, b, h, s, l);
        if (thisChance > chanceForName) {
            name = possibleName;
            chanceForName = thisChance;
        }
    }
    return name;
}

- (NSDictionary *)likelyNames
{
    NSMutableDictionary *names = [NSMutableDictionary dictionary];
    
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [self getRed:&red green:&green blue:&blue alpha:NULL];
    double r = red, g = green, b = blue;
    
    double hue;
    double saturation;
    double lightness;
    [self.class getCustomHue:&hue saturation:&saturation lightness:&lightness forRGB:r :g :b];
    
    //normalize color values so they range from -1 to 1
    normalize(&r);
    normalize(&g);
    normalize(&b);
    normalize(&hue);
    normalize(&saturation);
    normalize(&lightness);

    NSDictionary *chanceCalculators = [self.class chanceCalculators];
    for (NSString *possibleName in chanceCalculators) {
        ChanceCalculator chanceCalculator = chanceCalculators[possibleName];
        double chance = chanceCalculator(r, g, b, hue, saturation, lightness);
        names[possibleName] = @(chance);
    }
    return [names copy];
}

- (BOOL)dark {
    return self.brightness<.5;
}

- (double)brightness {
    CGFloat brightness;
    [self getHue:NULL saturation:NULL brightness:&brightness alpha:NULL];
    return (double)brightness;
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
