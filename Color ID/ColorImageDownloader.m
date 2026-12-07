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
typedef void(^ErrorCallback)(NSError *);

@interface ColorDownloaderDelegate : NSObject <NSURLSessionDataDelegate>
@property (strong) Completion completionBlock;
@property (strong) ByteCallback loadedBytes;
@property (strong) ByteCallback totalBytes;
@property (strong) ErrorCallback failureBlock;
- (id)initWithCompletionBlock:(Completion)cblock progressBlocks:(ByteCallback)loadedBytes :(ByteCallback)totalBytes failureBlock:(ErrorCallback)failure;
@property NSUInteger expectedBytes;
@property (strong, nonatomic) NSMutableData *dataLoading;
@end

@implementation ColorDownloaderDelegate

- (id)initWithCompletionBlock:(Completion)cblock progressBlocks:(ByteCallback)loadedBytes :(ByteCallback)totalBytes failureBlock:(ErrorCallback)failure;
{
    if (self=[super init]) {
        self.completionBlock = cblock;
        self.loadedBytes = loadedBytes;
        self.totalBytes = totalBytes;
        self.failureBlock = failure;
        self.dataLoading = [NSMutableData data];
    }
    return self;
}

- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveResponse:(NSURLResponse *)response completionHandler:(void (^)(NSURLSessionResponseDisposition))completionHandler
{
    NSInteger status = [response isKindOfClass:[NSHTTPURLResponse class]] ? [(NSHTTPURLResponse *)response statusCode] : 200;
    if (status < 200 || status >= 300) {
        completionHandler(NSURLSessionResponseCancel);
        return;
    }
    long long expected = response.expectedContentLength;
    self.expectedBytes = expected > 0 ? (NSUInteger)expected : 0;
    if (self.totalBytes && self.expectedBytes > 0) self.totalBytes(self.expectedBytes);
    completionHandler(NSURLSessionResponseAllow);
}

- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveData:(NSData *)data
{
    [self.dataLoading appendData:data];
    if (self.loadedBytes && self.expectedBytes > 0) self.loadedBytes(data.length);
}

- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error
{
    [session finishTasksAndInvalidate];
    UIImage *image = error ? nil : [[UIImage alloc] initWithData:self.dataLoading];
    if (image) {
        if (self.completionBlock) self.completionBlock(image, self.dataLoading.length);
    } else if (self.failureBlock) {
        self.failureBlock(error ?: [NSError errorWithDomain:@"Connection error" code:101 userInfo:@{NSLocalizedDescriptionKey : @"Could not download image"}]);
    }
}

@end

@implementation ColorImageDownloader

+ (void)downloadImageForURL:(NSURL *)url completionBlock:(void (^)(UIImage *, NSUInteger))completionBlock progressBlocks:(void (^)(NSUInteger))bytesLoaded :(void (^)(NSUInteger))bytesTotal failureBlock:(ErrorCallback)failed
{
    if (!url) {
        if (failed) failed([NSError errorWithDomain:@"Connection error" code:100 userInfo:@{NSLocalizedDescriptionKey : @"Could not create connection"}]);
        return;
    }
    if ([url.scheme isEqualToString:@"http"]) {
        NSURLComponents *components = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO];
        components.scheme = @"https";
        url = components.URL ?: url;
    }
    ColorDownloaderDelegate *delegate = [[ColorDownloaderDelegate alloc] initWithCompletionBlock:completionBlock progressBlocks:bytesLoaded :bytesTotal failureBlock:failed];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:delegate delegateQueue:[NSOperationQueue mainQueue]];
    [[session dataTaskWithURL:url] resume];
    [session finishTasksAndInvalidate];
}

// from http://stackoverflow.com/questions/3554244/uiimagepngrepresentation-issues-images-rotated-by-90-degrees
+ (UIImage *)rotateImage:(UIImage *)image
{
    // do not rescale, just rotate
    
    CGImageRef imgRef = image.CGImage;
    
    CGFloat width = CGImageGetWidth(imgRef);
    CGFloat height = CGImageGetHeight(imgRef);
    
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGRect bounds = CGRectMake(0, 0, width, height);
    
    CGSize imageSize = bounds.size;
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
        CGContextScaleCTM(context, -1, 1);
        CGContextTranslateCTM(context, -height, 0);
    }
    else {
        CGContextScaleCTM(context, 1, -1);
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
    if ([name rangeOfString:@"."].length != 1) {
        name = [name stringByAppendingPathExtension:@"png"];
    }
    NSString *path = [(NSString *)NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:name];
    UIImage *downloaded = [UIImage imageWithContentsOfFile:path];
    return downloaded;
}

+ (void)removeImageNamed:(NSString *)name {
    if ([name rangeOfString:@"."].length != 1) {
        name = [name stringByAppendingPathExtension:@"png"];
    }
    NSString *path = [(NSString *)NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:name];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    [fileManager removeItemAtPath:path error:NULL];
}

@end
