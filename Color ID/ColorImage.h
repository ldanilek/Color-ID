//
//  ColorImageNamer.h
//  Color ID
//
//  Created by Lee Danilek on 3/22/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

// better than a category because it can store the bitmap
@interface ColorImage : NSObject

// designated initializer. do NOT call init alone
- initWithImage:(UIImage *)image;
- (UIColor *)pixelColorAtPoint:(CGPoint)point; // returns nil if image hasn't been loaded
// destructor to free the bitmap
- (void)allDone;

@end
