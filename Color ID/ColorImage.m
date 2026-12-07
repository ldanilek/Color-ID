//
//  ColorImageNamer.m
//  Color ID
//
//  Created by Lee Danilek on 3/22/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import "ColorImage.h"

typedef int(^OffsetCalculator)(CGPoint);

@interface ColorImage ()

@property (strong) UIImage *image;
@property (atomic) unsigned char *data; // is threadsafe
@property (strong, atomic) OffsetCalculator offsetCalculation;

@end

@implementation ColorImage

- (instancetype)init
{
    [NSException raise:@"Color Image must be initialized with an image" format:@"ABORT"];
    return nil;
}

- (id)initWithImage:(UIImage *)image
{
    if (self = [super init]) {
        self.image = image;
        [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
            [self storeData];
        }];
    }
    return self;
}

- (void)storeData
{
    UIImage *image = self.image;
    CGFloat scale = image.scale > 0 ? image.scale : 1.0;
    UIImage *upright = image;
    if (image.imageOrientation != UIImageOrientationUp || !image.CGImage) {
        UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat preferredFormat];
        format.scale = scale;
        upright = [[[UIGraphicsImageRenderer alloc] initWithSize:image.size format:format] imageWithActions:^(UIGraphicsImageRendererContext *context) {
            [image drawInRect:(CGRect){CGPointZero, image.size}];
        }];
    }
    CGImageRef inImage = upright.CGImage;
    if (!inImage) return;

    // Create off screen bitmap context to draw the image into. Format ARGB is 4 bytes for each pixel: Alpa, Red, Green, Blue
    CGContextRef cgctx = [self.class createARGBBitmapContextFromImage:inImage];
    if (cgctx == NULL) { return; /* error */ }

    size_t w = CGImageGetWidth(inImage);
    size_t h = CGImageGetHeight(inImage);
    CGRect rect = {{0,0},{w,h}};

    self.offsetCalculation = ^int(CGPoint point) {
        long px = (long)floor(point.x * scale);
        long py = (long)floor(point.y * scale);
        if (px < 0 || py < 0 || px >= (long)w || py >= (long)h) return -1;
        return (int)(4 * (w * py + px));
    };

    CGContextDrawImage(cgctx, rect, inImage);
    self.data = CGBitmapContextGetData(cgctx);
    // The pixel buffer was allocated by us and is freed in -allDone / -dealloc.
    CGContextRelease(cgctx);
}

- (UIColor *)pixelColorAtPoint:(CGPoint)point {
    UIColor *color = nil;
    unsigned char *data = self.data;
    OffsetCalculator offsetCalculation = self.offsetCalculation;
    if (data != NULL && offsetCalculation) {
        int offset = offsetCalculation(point);
        if (offset < 0) return nil;
        int alpha =  data[offset];
        int red = data[offset+1];
        int green = data[offset+2];
        int blue = data[offset+3];
        if (alpha < 255) {
            red = green = blue = alpha = 255;
        }
        color = [UIColor colorWithRed:(red/255.0f) green:(green/255.0f) blue:(blue/255.0f) alpha:(alpha/255.0f)];
    }
    return color;
}

+ (CGContextRef)createARGBBitmapContextFromImage:(CGImageRef)inImage {
    
    CGContextRef    context = NULL;
    CGColorSpaceRef colorSpace;
    void *          bitmapData;
    size_t          bitmapByteCount;
    size_t          bitmapBytesPerRow;
    
    // Get image width, height. We'll use the entire image.
    size_t pixelsWide = CGImageGetWidth(inImage);
    size_t pixelsHigh = CGImageGetHeight(inImage);
    
    // Declare the number of bytes per row. Each pixel in the bitmap in this
    // example is represented by 4 bytes; 8 bits each of red, green, blue, and
    // alpha.
    bitmapBytesPerRow   = pixelsWide * 4;
    bitmapByteCount     = bitmapBytesPerRow * pixelsHigh;
    
    // Use the generic RGB color space.
    colorSpace = CGColorSpaceCreateDeviceRGB();
    if (colorSpace == NULL)
    {
        fprintf(stderr, "Error allocating color space\n");
        return NULL;
    }
    
    // Allocate memory for image data. This is the destination in memory
    // where any drawing to the bitmap context will be rendered.
    bitmapData = malloc( bitmapByteCount );
    if (bitmapData == NULL)
    {
        fprintf (stderr, "Memory not allocated!");
        CGColorSpaceRelease( colorSpace );
        return NULL;
    }
    
    // Create the bitmap context. We want pre-multiplied ARGB, 8-bits
    // per component. Regardless of what the source image format is
    // (CMYK, Grayscale, and so on) it will be converted over to the format
    // specified here by CGBitmapContextCreate.
    context = CGBitmapContextCreate (bitmapData,
                                     pixelsWide,
                                     pixelsHigh,
                                     8,      // bits per component
                                     bitmapBytesPerRow,
                                     colorSpace,
                                     (CGBitmapInfo)kCGImageAlphaPremultipliedFirst);
    if (context == NULL)
    {
        free (bitmapData);
        fprintf (stderr, "Context not created!");
    }
    
    // Make sure and release colorspace before returning
    CGColorSpaceRelease( colorSpace );
    
    return context;
}

- (void)allDone
{
    if (self.data)
    {
        free(self.data);
        self.data = NULL;
    }
}

- (void)dealloc
{
    if (self.data) free(self.data);
}

@end
