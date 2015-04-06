//
//  ColorCameraPreviewView.m
//  Color ID
//
//  Created by Lee Danilek on 4/3/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import "ColorCameraPreviewView.h"
#import <AVFoundation/AVFoundation.h>

@implementation ColorCameraPreviewView

+ (Class)layerClass
{
    return [AVCaptureVideoPreviewLayer class];
}

- (AVCaptureSession *)session
{
    return [(AVCaptureVideoPreviewLayer *)[self layer] session];
}

- (void)setSession:(AVCaptureSession *)session
{
    self.clipsToBounds = YES; // if no, on ipad there will be some of the video still showing at the end of the dismiss animation
    [(AVCaptureVideoPreviewLayer *)[self layer] setVideoGravity:AVLayerVideoGravityResizeAspectFill]; // absolutely necessary for ipad
    [(AVCaptureVideoPreviewLayer *)[self layer] setSession:session];
}

- (void)freeze
{
    [(AVCaptureVideoPreviewLayer *)[self layer] connection].enabled = NO;
}

@end
