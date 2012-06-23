//
//  ColorViewController.h
//  Color ID
//
//  Created by Lee Danilek on 6/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ColorViewController : UIViewController <UINavigationControllerDelegate, UIImagePickerControllerDelegate, UIActionSheetDelegate, UITextFieldDelegate, UIAlertViewDelegate>

+ (NSString *)nameOfColorWithRed:(CGFloat)red blue:(CGFloat)blue green:(CGFloat)green;
+ (BOOL)colorBlind;
+ (NSDictionary *)colors;
- (void)displayColor:(UIColor *)color;
@property (retain) IBOutlet UISlider *redSlider;
@property (retain) IBOutlet UISlider *greenSlider;
@property (retain) IBOutlet UISlider *blueSlider;
@property (retain) IBOutlet UILabel *redLabel;
@property (retain) IBOutlet UILabel *greenLabel;
@property (retain) IBOutlet UILabel *blueLabel;

@property (retain) IBOutlet UITextField *nameField;
@property (retain) IBOutlet UIImageView *imageView;
@property (retain, nonatomic) UIImage *image;
@property (retain) IBOutlet UIView *imageCoverView;
@property (retain) IBOutlet UIScrollView *scrollView;
@property (weak) IBOutlet UIButton *selectImageButton;
- (IBAction)setColorImage:(UIButton *)sender;
+ (CGContextRef)createARGBBitmapContextFromImage:(CGImageRef)inImage;
+ (UIColor*) getPixelColorAtLocation:(CGPoint)point inImage:(UIImage *)colorImage;
- (IBAction)sliderMoved:(UISlider *)sender;

@property (strong) UIPopoverController *popover;

@end
