//
//  ColorCameraPreviewView.h
//  Color ID
//
//  Created by Lee Danilek on 4/3/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@class AVCaptureSession;

@interface ColorCameraPreviewView : UIView

@property (nonatomic) AVCaptureSession *session;

- (void)freeze;

@end
