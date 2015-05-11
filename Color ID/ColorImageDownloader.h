//
//  ColorImageDownloader.h
//  Color ID
//
//  Created by Lee Danilek on 3/22/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

// this class is pretty much copied from the yale app. even so, I wrote >90% of it.

#import <Foundation/Foundation.h>

@interface ColorImageDownloader : NSObject

+ (void)downloadImageForURL:(NSURL *)url completionBlock:(void (^)(UIImage *, NSUInteger))completionBlock progressBlocks:(void (^)(NSUInteger))bytesLoaded :(void (^)(NSUInteger))bytesTotal failureBlock:(void (^)(NSError *))failed;

+ (NSString *)storeImage:(UIImage *)image named:(NSString *)name; // this name doesn't have an extension. .png is added automatically. the path with extension is returned
+ (UIImage *)getImageNamed:(NSString *)name; // this name has an extension. if it doesn't, .png is added automatically
+ (void)removeImageNamed:(NSString *)name; // has extension, or adds .png automatically

@end
