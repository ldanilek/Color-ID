//
//  ColorCameraSamplerViewController.h
//  Color ID
//
//  Created by Lee Danilek on 4/3/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol CameraSamplerDelegate <NSObject>

- (void)cameraSamplerCanceled;
- (void)cameraSamplerTookPhoto:(UIImage *)image;

@end

@interface ColorCameraSamplerViewController : UIViewController

@property (weak) id <CameraSamplerDelegate> delegate;

@end
