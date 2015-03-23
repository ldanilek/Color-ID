//
//  ColorImageDownloader.m
//  Color ID
//
//  Created by Lee Danilek on 3/22/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import "ColorImageDownloader.h"

//define a little class here to keep track of the progress of loading an image.
typedef void(^Completion)(UIImage*, NSUInteger);
typedef void(^ByteCallback)(NSUInteger);

@interface ColorDownloaderDelegate : NSObject <NSURLConnectionDataDelegate>

@property (strong) Completion completionBlock;
@property (strong) ByteCallback loadedBytes;
@property (strong) ByteCallback totalBytes;
- (id)initWithCompletionBlock:(Completion)cblock progressBlocks:(ByteCallback)loadedBytes :(ByteCallback)totalBytes;
@property NSUInteger expectedBytes;
@property (strong, nonatomic) NSMutableData *dataLoading;

@end

@implementation ColorDownloaderDelegate

- (id)initWithCompletionBlock:(Completion)cblock progressBlocks:(ByteCallback)loadedBytes :(ByteCallback)totalBytes
{
    if (self=[super init]) {
        self.completionBlock = cblock;
        self.loadedBytes = loadedBytes;
        self.totalBytes = totalBytes;
    }
    return self;
}

- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data
{
    [self.dataLoading appendData:data];
    if (self.loadedBytes) self.loadedBytes(data.length);
    if (self.dataLoading.length >= self.expectedBytes) {
        UIImage *image = [[UIImage alloc] initWithData:self.dataLoading];
        self.completionBlock(image, self.expectedBytes);
    }
}

- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response
{
    self.expectedBytes = (NSUInteger)response.expectedContentLength;
    // if the following line throws an exception, check the URL carefully, it's probably a 404 error
    self.dataLoading = [NSMutableData dataWithCapacity:self.expectedBytes];
    if (self.totalBytes) self.totalBytes(self.expectedBytes);
}

@end

@implementation ColorImageDownloader

+ (void)downloadImageForURL:(NSURL *)url completionBlock:(void (^)(UIImage *, NSUInteger))completionBlock progressBlocks:(void (^)(NSUInteger))bytesLoaded :(void (^)(NSUInteger))bytesTotal
{
    //Return UIImage for URL
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    [NSURLConnection connectionWithRequest:request delegate:[[ColorDownloaderDelegate alloc] initWithCompletionBlock:completionBlock progressBlocks:bytesLoaded :bytesTotal]];
}

// from http://stackoverflow.com/questions/3554244/uiimagepngrepresentation-issues-images-rotated-by-90-degrees
+ (UIImage *)rotateImage:(UIImage *)image
{
    int kMaxResolution = 640;
    
    CGImageRef imgRef = image.CGImage;
    
    CGFloat width = CGImageGetWidth(imgRef);
    CGFloat height = CGImageGetHeight(imgRef);
    
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGRect bounds = CGRectMake(0, 0, width, height);
    if (width > kMaxResolution || height > kMaxResolution) {
        CGFloat ratio = width/height;
        if (ratio > 1) {
            bounds.size.width = kMaxResolution;
            bounds.size.height = bounds.size.width / ratio;
        }
        else {
            bounds.size.height = kMaxResolution;
            bounds.size.width = bounds.size.height * ratio;
        }
    }
    
    CGFloat scaleRatio = bounds.size.width / width;
    CGSize imageSize = CGSizeMake(CGImageGetWidth(imgRef), CGImageGetHeight(imgRef));
    CGFloat boundHeight;
    UIImageOrientation orient = image.imageOrientation;
    switch(orient) {
            
        case UIImageOrientationUp: //EXIF = 1
            transform = CGAffineTransformIdentity;
            break;
            
        case UIImageOrientationUpMirrored: //EXIF = 2
            transform = CGAffineTransformMakeTranslation(imageSize.width, 0.0);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            break;
            
        case UIImageOrientationDown: //EXIF = 3
            transform = CGAffineTransformMakeTranslation(imageSize.width, imageSize.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationDownMirrored: //EXIF = 4
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.height);
            transform = CGAffineTransformScale(transform, 1.0, -1.0);
            break;
            
        case UIImageOrientationLeftMirrored: //EXIF = 5
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, imageSize.width);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationLeft: //EXIF = 6
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.width);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationRightMirrored: //EXIF = 7
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeScale(-1.0, 1.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
            
        case UIImageOrientationRight: //EXIF = 8
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, 0.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
            
        default:
            [NSException raise:NSInternalInconsistencyException format:@"Invalid image orientation"];
            
    }
    
    UIGraphicsBeginImageContext(bounds.size);
    
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    if (orient == UIImageOrientationRight || orient == UIImageOrientationLeft) {
        CGContextScaleCTM(context, -scaleRatio, scaleRatio);
        CGContextTranslateCTM(context, -height, 0);
    }
    else {
        CGContextScaleCTM(context, scaleRatio, -scaleRatio);
        CGContextTranslateCTM(context, 0, -height);
    }
    
    CGContextConcatCTM(context, transform);
    
    CGContextDrawImage(UIGraphicsGetCurrentContext(), CGRectMake(0, 0, width, height), imgRef);
    UIImage *imageCopy = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return imageCopy;
}

+ (NSString *)storeImage:(UIImage *)image named:(NSString *)name
{
    NSString *newFileName = [name stringByAppendingPathExtension:@"png"];
    
    //make sure it's oriented right
    image = [self rotateImage:image];
    
    // from http://stackoverflow.com/questions/14531912/storing-images-locally-on-an-ios-device
    NSData *imageData = UIImagePNGRepresentation(image);
    
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = paths.lastObject;
    
    NSString *path = newFileName; // this will be stored, for later access. must be appended to documents path
    
    NSString *imagePath = [documentsDirectory stringByAppendingPathComponent:path];
    
    if (!imagePath || ![imageData writeToFile:imagePath atomically:YES])
    {
        NSLog(@"Could not store image in documents directory at %@", imagePath);
        return nil;
    }
    
    NSLog(@"Saved image to path:%@", imagePath);
    return path;
}

+ (UIImage *)getImageNamed:(NSString *)name
{
    if ([name rangeOfString:@"."].length == 1) {
        name = [name stringByAppendingPathExtension:@"png"];
    }
    NSString *path = [(NSString *)NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:name];
    UIImage *downloaded = [UIImage imageWithContentsOfFile:path];
    return downloaded;
}

@end
