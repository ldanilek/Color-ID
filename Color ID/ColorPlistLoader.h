//
//  ColorPlistLoader.h
//  Color ID
//
//  Created by Lee Danilek on 4/20/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol PlistLoaderDelegate <NSObject>

- (void)plistLoaderNamed:(NSString *)name updatedPlist:(NSDictionary *)plist;

@end

@interface ColorPlistLoader : NSObject

// name must be unique to the file being loaded (used to store expiration date)
// default name is of form "ColorResults" where "ColorResults.plist" is the project file name
- (id)initWithName:(NSString *)name defaultName:(NSString *)projectName url:(NSString *)url delegate:(id <PlistLoaderDelegate>)delegate;

- (NSDictionary *)plist;

@end
