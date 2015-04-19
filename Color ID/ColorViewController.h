//
//  ColorViewController.h
//  Color ID
//
//  Created by Lee Danilek on 6/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ColorImageView.h"

@interface ColorViewController : UIViewController <UINavigationControllerDelegate, UIImagePickerControllerDelegate, UIActionSheetDelegate, UITextFieldDelegate, UIScrollViewDelegate>

+ (BOOL)colorBlind;
- (void)displayColor:(UIColor *)color;
@property (strong) IBOutlet UISlider *redSlider;
@property (strong) IBOutlet UISlider *greenSlider;
@property (strong) IBOutlet UISlider *blueSlider;
@property (strong) IBOutlet UIProgressView *redAmount;
@property (strong) IBOutlet UIProgressView *greenAmount;
@property (strong) IBOutlet UIProgressView *blueAmount;
// @property (retain) IBOutlet UILabel *redLabel;
// @property (retain) IBOutlet UILabel *greenLabel;
// @property (retain) IBOutlet UILabel *blueLabel;

@property (retain) IBOutlet UILabel *nameLabel;
@property (retain) IBOutlet UIImageView *imageView;
@property (retain, nonatomic) UIImage *image;
@property (retain) IBOutlet UIView *imageCoverView;
@property (strong, nonatomic) IBOutlet ColorImageView *imageDrawView;
@property (retain) IBOutlet UIScrollView *scrollView;
@property (weak) IBOutlet UIButton *libraryButton;
@property (weak) IBOutlet UIButton *samplesButton;
@property (weak) IBOutlet UIButton *cameraButton;
- (IBAction)sliderMoved:(UISlider *)sender;
- (IBAction)openCamera:(id)sender;
- (IBAction)openLibary:(id)sender;
- (IBAction)openSamples:(id)sender;

@property (strong) UIPopoverController *popover;

@end
