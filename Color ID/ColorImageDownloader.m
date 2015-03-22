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

@end
