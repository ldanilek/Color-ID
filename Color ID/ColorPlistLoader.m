//
//  ColorPlistLoader.m
//  Color ID
//
//  Created by Lee Danilek on 4/20/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import "ColorPlistLoader.h"

@interface ColorPlistLoader ()

@property (strong) NSString *name;
@property (strong, nonatomic) NSDictionary *results;
@property (weak) id <PlistLoaderDelegate> delegate;

@end

@implementation ColorPlistLoader

@synthesize results = _results;
- (void)setResults:(NSDictionary *)results
{
    if (!results) return;
    _results = results;
    if ([NSThread isMainThread]) {
        [self.delegate plistLoaderNamed:self.name updatedPlist:results];
    } else {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.delegate plistLoaderNamed:self.name updatedPlist:results];
        });
    }
}

- (id)initWithName:(NSString *)name defaultName:(NSString *)projectName url:(NSString *)url delegate:(id<PlistLoaderDelegate>)delegate
{
    if (!(self=[super init])) return nil;
    self.delegate = delegate;
    self.name = name;
    NSString *resultsUpdateKey = [NSString stringWithFormat:@"key for expiration date of %@", name];
    NSString *localFileName = [NSString stringWithFormat:@"Cached_%@.plist", projectName];
    
    // asynchronously try to update or access the cache.
    [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
        
        NSDate *dateToUpdate = [[NSUserDefaults standardUserDefaults] objectForKey:resultsUpdateKey];
        // should reload cache
        NSString *pathToLocalFile = [(NSString *)NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:localFileName];
        BOOL lookOnline = !dateToUpdate || [dateToUpdate timeIntervalSinceNow] < 0;
        if (lookOnline) {
            // update cache asynchronously
            
            NSLog(@"Updating cache");
            NSDictionary *internetResults = [NSDictionary dictionaryWithContentsOfURL:[NSURL URLWithString:url]];
            if (internetResults) {
                NSLog(@"Downloading data succeeded");
                NSLog(@"Online Data found: %@", internetResults);
                self.results = internetResults;
                
                // store cache file asynchronously
                if ([internetResults writeToFile:pathToLocalFile atomically:YES]) {
                    NSTimeInterval interval = 60*60*24; // one day
                    NSDate *expirationDate = [NSDate dateWithTimeIntervalSinceNow:interval]; // update every day
                    [[NSUserDefaults standardUserDefaults] setObject:expirationDate forKey:resultsUpdateKey];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    NSLog(@"Update cache succeeded. Cache expires %@", expirationDate);
                } else {
                    NSLog(@"Storing cached file failed");
                }
            } else {
                lookOnline = NO;
                // might not be able to access internet
                NSLog(@"Accessing internet file failed.");
            }
        }
        if (!lookOnline) {
            // load from the cache
            NSLog(@"Accessing local cache");
            NSDictionary *localResults = [NSDictionary dictionaryWithContentsOfFile:pathToLocalFile];
            if (localResults) {
                NSLog(@"Cache Data found: %@", localResults);
                NSLog(@"Cache expires: %@", dateToUpdate);
                self.results = localResults;
            }
        }
    }];
    
    // this is guarenteed to succeed (loading the project file), but there could be a better version online or in cache
    // this method should be as fast as possible, even the first time. don't want to load synchronously twice, so load a worse file that must exist first. then, try to load the better file from the cache.
    NSLog(@"Using project data");
    NSDictionary *projectResults = [NSDictionary dictionaryWithContentsOfFile:[[NSBundle mainBundle] pathForResource:projectName ofType:@"plist"]];
    if (!self.results) {
        // if somehow the cache has loaded faster, don't reload from project
        NSLog(@"Project data: %@", projectResults);
        self.results = projectResults;
    }
    return self;
}

- (NSDictionary *)plist {
    return self.results;
}

@end
