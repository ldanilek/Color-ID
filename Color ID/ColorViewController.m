//
//  ColorViewController.m
//  Color ID
//
//  Created by Lee Danilek on 6/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ColorViewController.h"
#import "ColorNamePickerViewController.h"
#import "UIColor+Naming.h"
#import "ColorImage.h"
#import "ColorCollectDataViewController.h"
#import "ColorSamplerTableViewController.h"
#import "ColorImageDownloader.h"
#import <QuartzCore/QuartzCore.h>
#import <WebKit/WebKit.h>
#import "ColorCameraSamplerViewController.h"

//#define WHEEL

@interface ColorViewController () <ColorSearchDelegate, ColorSamplerDelegate, WKNavigationDelegate, CameraSamplerDelegate, UIPopoverPresentationControllerDelegate, PlistLoaderDelegate> {
    BOOL presentedWheel;
}
@property BOOL presentingAlert;
@property double zoomScaleAtTap;

@property (strong) UIColor *displayedColor;

@property ColorImage *imageColorFinder;

@property BOOL slidersExpanded;
@property UIEdgeInsets appliedSafeInsets;
@property int expansionAnimations;

@end

@implementation ColorViewController

@synthesize plistLoader=_plistLoader;

- (ColorPlistLoader *)plistLoader
{
    if (!_plistLoader) {
        _plistLoader = [[ColorPlistLoader alloc] initWithName:@"Sample Photos" defaultName:@"SamplePhotos" url:@"https://www.leedanilek.com/colorid_data/SamplePhotos.plist" delegate:self];
    }
    return _plistLoader;
}

- (void)plistLoaderNamed:(NSString *)name updatedPlist:(NSDictionary *)plist
{
    [[self currentlyDisplayedSampler] plistLoaderNamed:name updatedPlist:plist];
}

@synthesize shrunkenImages=_shrunkenImages;

- (void)presentationControllerDidDismiss:(UIPresentationController *)presentationController {
    self.samplesButton.enabled = YES;
    self.libraryButton.enabled = YES;
}

- (IBAction)buttonPressed:(UIView *)sender
{
    sender.alpha = 0.5;
}

- (IBAction)buttonUnpressed:(UIView *)sender
{
    sender.alpha = 1;
}

- (void)cameraSamplerCanceled
{
    [self dismissViewControllerAnimated:YES completion:nil];
    self.cameraButton.enabled = YES;
}

- (void)cameraSamplerTookPhoto:(UIImage *)image
{
    [self imagePicked:image];
    [self dismissViewControllerAnimated:YES completion:nil];
    self.cameraButton.enabled = YES;
}

- (IBAction)openCamera:(id)sender
{
    [self performSegueWithIdentifier:@"Camera" sender:sender];
    self.cameraButton.enabled = NO;
}

@synthesize detailObjects=_detailObjects;

- (ColorSamplerTableViewController *)currentlyDisplayedSampler
{
    if ([self.presentedViewController respondsToSelector:@selector(viewControllers)]) {
        ColorSamplerTableViewController *sampler = [(UINavigationController *)self.presentedViewController viewControllers].lastObject;
        if ([sampler isKindOfClass:[ColorSamplerTableViewController class]]) {
            return sampler;
        }
    }
    return nil;
}

- (void)fullReloadSampler {
    [self.currentlyDisplayedSampler reload];
}

- (void)reloadSamplerAtIndex:(int)index
{
    [[self currentlyDisplayedSampler] reloadAtIndex:index];
}

@synthesize scrollView=_scrollView;
@synthesize imageDrawView=_imageDrawView;

- (void)colorSearch:(ColorNamePickerViewController *)search pickedColor:(NSString *)colorSearchName {
    UIColor *color = [UIColor colorNamed:colorSearchName];
    self.imageDrawView.drawCrosshairs=NO;
    [self displayColor:color];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)cancelSearch:(ColorNamePickerViewController *)search withPartialColor:(NSString *)colorName {
    if (colorName.length) {
        UIColor *color = [UIColor closestColorToName:colorName];
        [self displayColor:color];
        self.imageDrawView.drawCrosshairs=NO;
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)colorSampler:(ColorSamplerTableViewController *)sampler choseImage:(UIImage *)image
{
    self.image = image;
    [self dismissViewControllerAnimated:YES completion:nil];
    self.samplesButton.enabled = YES;
}

- (void)samplerCanceled:(ColorSamplerTableViewController *)sampler
{
    [self dismissViewControllerAnimated:YES completion:nil];
    self.samplesButton.enabled = YES;
}

@synthesize imageView;

- (UIImage *)image
{
    return self.imageView.image;
}

#define CURRENT_IMAGE_NAME @"current_image"

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
    self.libraryButton.enabled = YES;
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    UIImage *newImage = [info objectForKey:UIImagePickerControllerEditedImage];
    if (!newImage) newImage = [info objectForKey:UIImagePickerControllerOriginalImage];
    // store it locally. this way it will be in nice png format (I noticed downloaded sample images work better than camera images, so this is a hack)
    [self imagePicked:newImage];
    [self dismissViewControllerAnimated:YES completion:nil];
    self.libraryButton.enabled = YES;
}

- (void)imagePicked:(UIImage *)image
{
    [ColorImageDownloader storeImage:image named:CURRENT_IMAGE_NAME];
    self.image = [ColorImageDownloader getImageNamed:CURRENT_IMAGE_NAME];
}

- (void)showPhotoSampler {
    [self performSegueWithIdentifier:@"Sample" sender:self];
}

- (void)pickerForSourceType:(UIImagePickerControllerSourceType)sourceType
{
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    BOOL inPopover = self.traitCollection.userInterfaceIdiom==UIUserInterfaceIdiomPad;
    picker.sourceType = sourceType;
    if (sourceType == UIImagePickerControllerSourceTypeCamera) {
        inPopover=NO;
    }
    //picker.allowsEditing=YES; // if yes, this will allow resize and crop, but in some cases some cropping is mandatory, so this isn't good
    picker.delegate=self;
    if (inPopover) {
        picker.modalPresentationStyle = UIModalPresentationPopover;
        picker.popoverPresentationController.sourceView = self.libraryButton;
        picker.popoverPresentationController.permittedArrowDirections = UIPopoverArrowDirectionDown;
        picker.popoverPresentationController.delegate = self;
        // picker.contentSizeForViewInPopover = CGSizeMake(100, 200);
        // self.popover = [[UIPopoverController alloc] initWithContentViewController:picker];
        // [self.popover presentPopoverFromRect:[self.view convertRect:self.libraryButton.frame fromView:self.libraryButton.superview] inView:self.view permittedArrowDirections:UIPopoverArrowDirectionDown animated:YES];
        // self.popover.delegate = self;
    } else {
        picker.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    }
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)collectData {
    ColorCollectDataViewController *collect = [[ColorCollectDataViewController alloc] init];
    [self presentViewController:collect animated:YES completion:nil];
}

- (void)choosePhotoWithChooserType:(NSString *)type {
    if ([type isEqualToString:@"Camera"]) {
        [self pickerForSourceType:UIImagePickerControllerSourceTypeCamera];
    } else if ([type isEqualToString:@"Photo Library"]) {
        [self pickerForSourceType:UIImagePickerControllerSourceTypePhotoLibrary];
    } else if ([type isEqualToString:@"Saved Photos Album"]) {
        [self pickerForSourceType:UIImagePickerControllerSourceTypeSavedPhotosAlbum];
    } else if ([type isEqualToString:@"Collect Data"]) {
        [self collectData];
    } else if ([type isEqualToString:@"Sample Photos"]) {
        [self showPhotoSampler];
    }
}

// damn typo. don't want to fix storyboards
- (IBAction)openLibary:(UIButton *)sender
{
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) {
        [self choosePhotoWithChooserType:@"Photo Library"];
    } else if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeSavedPhotosAlbum]) {
        [self choosePhotoWithChooserType:@"Saved Photos Album"];
    }
    sender.enabled = NO;
}

- (IBAction)openSamples:(UIButton *)sender
{
    sender.enabled = NO;
    [self showPhotoSampler];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Release any cached data, images, etc that aren't in use.
}

- (void)analyzeTap:(UITapGestureRecognizer *)tap
{
    if (CGRectContainsPoint(self.imageView.frame, [tap locationInView:self.imageView.superview])) {
        CGPoint point = [tap locationInView:self.imageView];
        self.imageDrawView.locationOfInterest=[tap locationInView:self.imageDrawView];
        self.imageDrawView.drawCrosshairs=YES;
        UIColor *color = [self.imageColorFinder pixelColorAtPoint:point];
        self.imageDrawView.colorAtPoint = color;
        [self displayColor:color];
    }
    
}

// input can be nil
- (void)displayColor:(UIColor *)color
{
    if (!color) return;
    self.displayedColor = color;
    self.nameLabel.backgroundColor = color;
    // CGFloat hue;
    // CGFloat saturation;
    // CGFloat brightness;
    CGFloat alpha;
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    // [color getHue:&hue saturation:&saturation brightness:&brightness alpha:&alpha];
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    self.greenSlider.value=green;
    self.redSlider.value=red;
    self.blueSlider.value=blue;
    [self.greenAmount setProgress:green animated:YES];
    [self.redAmount setProgress:red animated:YES];
    [self.blueAmount setProgress:blue animated:YES];
    // self.greenLabel.text=[NSString stringWithFormat:@"%d", (int)round(green*100)];
    // self.redLabel.text=[NSString stringWithFormat:@"%d", (int)round(red*100)];
    // self.blueLabel.text = [NSString stringWithFormat:@"%d", (int)round(blue*100)];
    /*
    self.greenLabel.accessibilityValue = self.greenLabel.text=[self.greenLabel.text stringByAppendingString:@"%"];
    self.redLabel.accessibilityValue = self.redLabel.text=[self.redLabel.text stringByAppendingString:@"%"];
    self.blueLabel.accessibilityValue = self.blueLabel.text=[self.blueLabel.text stringByAppendingString:@"%"];
     */
    if (red>.5 || green > 0.5 || blue > 0.5) self.nameLabel.textColor=[UIColor blackColor];
    else self.nameLabel.textColor=[UIColor whiteColor];
    self.nameLabel.accessibilityValue = self.nameLabel.text = [color name];
    //[self performSelector:@selector(afterVoiceover) withObject:nil afterDelay:8];
    
}
/*
- (void)afterVoiceover
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(afterVoiceover) object:nil];
    NSString *announcement = [NSString stringWithFormat:@"color %@ selected", self.displayedColor.name];
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, announcement);
}
*/
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Search Color"]) {
        ColorNamePickerViewController *searchViewController = [[segue.destinationViewController viewControllers] lastObject];
        searchViewController.colorOptions=[NSSet setWithArray:[[UIColor searchColors] allKeys]];
        searchViewController.delegate=self;
    } else if ([segue.identifier isEqualToString:@"Wheel"]) {
        UINavigationController *controller = segue.destinationViewController;
        UIViewController *view = [[controller viewControllers] lastObject];
        view.title=@"Color Wheel";
        view.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(dismiss)];
    } else if ([segue.identifier isEqualToString:@"Sample"]) {
        UINavigationController *nav = segue.destinationViewController;
        ColorSamplerTableViewController *sampler = nav.viewControllers.lastObject;
        sampler.delegate = self;
    } else if ([segue.identifier isEqualToString:@"Camera"]) {
        ColorCameraSamplerViewController * dest = segue.destinationViewController;
        dest.delegate = self;
    }
}

- (void)dismiss {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)searchColors:(id)sender
{
    [self performSegueWithIdentifier:@"Search Color" sender:sender];
}

+ (BOOL)colorBlind
{
    return YES;//[[[NSUserDefaults standardUserDefaults] objectForKey:@"ColorBlind"] boolValue];
}

#pragma mark - View lifecycle

- (void)setImage:(UIImage *)image {
    self.scrollView.zoomScale = 1;
    self.imageDrawView.drawCrosshairs=NO;
    self.scrollView.clipsToBounds=NO;
    self.imageView.image=image;
    self.imageCoverView.frame=CGRectMake(0, 0, image.size.width, image.size.height);
    self.imageView.frame=self.imageCoverView.bounds;
    self.scrollView.contentSize=self.imageCoverView.bounds.size;
    self.scrollView.contentOffset = CGPointMake(MAX(0, (self.scrollView.contentSize.width-self.scrollView.bounds.size.width)/2), MAX(0, (self.scrollView.contentSize.height-self.scrollView.bounds.size.height)/2));
    [self scrollViewDidScroll:self.scrollView];
    [self scrollViewDidEndZooming:self.scrollView withView:self.imageCoverView atScale:self.scrollView.zoomScale];
    [self.imageColorFinder allDone];
    self.imageColorFinder = [[ColorImage alloc] initWithImage:image];
}

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    return self.imageCoverView;
}

- (void)scrollViewDidEndZooming:(UIScrollView *)scrollView withView:(UIView *)view atScale:(CGFloat)scale {
    if (self.imageDrawView.doNotUpdate) return;
    self.imageDrawView.doNotUpdate = YES;
    BOOL shouldDraw = self.imageDrawView.drawCrosshairs;
    self.imageDrawView.alpha = 0; //don't want flashy behavior when zooming in certain circumstances
    self.imageDrawView.drawCrosshairs=NO;
    //center when scrolled too big
    float offsetX = MAX((scrollView.bounds.size.width-scrollView.contentSize.width)/2, 0);
    float offsetY = MAX((scrollView.bounds.size.height-scrollView.contentSize.height)/2, 0);
    [UIView animateWithDuration:0.2 animations:^{
        self.imageCoverView.center = CGPointMake(scrollView.contentSize.width*0.5+offsetX, scrollView.contentSize.height*0.5+offsetY);
    } completion:^(BOOL finished) {
        self.imageDrawView.doNotUpdate = NO;
        self.imageDrawView.offsetDueToCentering = CGPointMake(offsetX, offsetY);
        self.imageDrawView.drawCrosshairs = shouldDraw;
    }];
    
}

- (void)scrollViewDidZoom:(UIScrollView *)scrollView {
    self.imageDrawView.zoomScaleOfImageView = scrollView.zoomScale;
    self.imageDrawView.offsetOfImageView=scrollView.contentOffset;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    self.imageDrawView.offsetOfImageView=scrollView.contentOffset;
}

- (void)longPress:(UILongPressGestureRecognizer *)longPress {
    if (self.presentingAlert) return;
    self.presentingAlert = YES;
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *saveAction = [UIAlertAction actionWithTitle:@"Save Photo" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        UIImageWriteToSavedPhotosAlbum(self.image, self, @selector(image:didFinishSavingWithError:contextInfo:), NULL);
        self.presentingAlert = NO;
    }];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        self.presentingAlert = NO;
    }];
    [actionSheet addAction:saveAction];
    [actionSheet addAction:cancelAction];
    [self presentViewController:actionSheet animated:YES completion:nil];
}

- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)context {
    
}

- (IBAction)expandSliders:(id)sender
{
    self.expansionAnimations++;
    CGFloat redChange = 15;
    CGFloat greenChange = 40;
    CGFloat blueChange = 65;
    CGFloat backgroundGrow = 80;
    NSTimeInterval duration = 0.5;
    self.imageDrawView.drawCrosshairs = NO; // crosshairs end up in the wrong place or get distorted if this doesn't happen
    if (self.slidersExpanded) {
        redChange *= -1;
        greenChange *= -1;
        blueChange *= -1;
        backgroundGrow *= -1;
        // remove sliders
        [UIView animateWithDuration:duration delay:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{
            self.redSlider.alpha = 0;
            self.greenSlider.alpha = 0;
            self.blueSlider.alpha = 0;
            self.redAmount.alpha = 1;
            self.greenAmount.alpha = 1;
            self.blueAmount.alpha = 1;
            self.redSlider.center = self.redAmount.center = CGPointMake(self.redSlider.center.x, self.redSlider.center.y+redChange);
            self.greenSlider.center = self.greenAmount.center = CGPointMake(self.greenSlider.center.x, self.greenSlider.center.y+greenChange);
            self.blueSlider.center = self.blueAmount.center = CGPointMake(self.blueSlider.center.x, self.blueSlider.center.y+blueChange);
            CGRect oldFrame = self.blueSlider.superview.frame;
            self.blueSlider.superview.frame = CGRectMake(oldFrame.origin.x, oldFrame.origin.y, oldFrame.size.width, oldFrame.size.height+backgroundGrow);
            oldFrame = self.scrollView.frame;
            self.scrollView.frame = CGRectMake(oldFrame.origin.x, oldFrame.origin.y+backgroundGrow, oldFrame.size.width, oldFrame.size.height-backgroundGrow);
            self.imageDrawView.frame = self.scrollView.frame;
        } completion:^(BOOL finished) {
            if (--self.expansionAnimations == 0) {
                NSLog(@"Un-expand finished. Hiding sliders");
                self.redSlider.hidden = YES;
                self.greenSlider.hidden = YES;
                self.blueSlider.hidden = YES;
            }
        }];
    } else {
        self.redSlider.hidden = NO;
        self.greenSlider.hidden = NO;
        self.blueSlider.hidden = NO;
        [UIView animateWithDuration:duration delay:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{
            self.redSlider.alpha = 1;
            self.greenSlider.alpha = 1;
            self.blueSlider.alpha = 1;
            self.redAmount.alpha = 0;
            self.greenAmount.alpha = 0;
            self.blueAmount.alpha = 0;
            self.redSlider.center = self.redAmount.center = CGPointMake(self.redSlider.center.x, self.redSlider.center.y+redChange);
            self.greenSlider.center = self.greenAmount.center = CGPointMake(self.greenSlider.center.x, self.greenSlider.center.y+greenChange);
            self.blueSlider.center = self.blueAmount.center = CGPointMake(self.blueSlider.center.x, self.blueSlider.center.y+blueChange);
            CGRect oldFrame = self.blueSlider.superview.frame;
            self.blueSlider.superview.frame = CGRectMake(oldFrame.origin.x, oldFrame.origin.y, oldFrame.size.width, oldFrame.size.height+backgroundGrow);
            oldFrame = self.scrollView.frame;
            self.scrollView.frame = CGRectMake(oldFrame.origin.x, oldFrame.origin.y+backgroundGrow, oldFrame.size.width, oldFrame.size.height-backgroundGrow);
            self.imageDrawView.frame = self.scrollView.frame;
        } completion:^(BOOL finished) {
            if (--self.expansionAnimations == 0) {
                NSLog(@"Expand finished");
            }
        }];
    }
    self.slidersExpanded = !self.slidersExpanded;
}

// doesn't do anything, but necessary so tap on slider isn't interpreted as tap on background of slider, which would dismiss sliders.
- (void)tapOnSlider:(UISlider *)slider {
    //NSLog(@"Tap on slider %@", slider);
}

- (void)viewDidLoad
{
    CGFloat sliderHeight = 31;
    CGRect sliderFrame = self.redAmount.frame;
    sliderFrame.size.height = sliderHeight;
    self.redSlider = [[UISlider alloc] initWithFrame:sliderFrame];
    self.redSlider.center = self.redAmount.center;
    self.redSlider.minimumTrackTintColor = [UIColor redColor];
    self.greenSlider = [[UISlider alloc] initWithFrame:sliderFrame];
    self.greenSlider.center = self.greenAmount.center;
    self.greenSlider.minimumTrackTintColor = [UIColor greenColor];
    self.blueSlider = [[UISlider alloc] initWithFrame:sliderFrame];
    self.blueSlider.center = self.blueAmount.center;
    self.blueSlider.minimumTrackTintColor = [UIColor blueColor];
    [self.blueAmount.superview addSubview:self.blueSlider];
    [self.greenAmount.superview addSubview:self.greenSlider];
    [self.redAmount.superview addSubview:self.redSlider];
    self.redSlider.alpha = 0;
    self.greenSlider.alpha = 0;
    self.blueSlider.alpha = 0;
    self.redSlider.hidden = YES;
    self.greenSlider.hidden = YES;
    self.blueSlider.hidden = YES;
    [self.redSlider addTarget:self action:@selector(sliderMoved:) forControlEvents:UIControlEventValueChanged];
    [self.greenSlider addTarget:self action:@selector(sliderMoved:) forControlEvents:UIControlEventValueChanged];
    [self.blueSlider addTarget:self action:@selector(sliderMoved:) forControlEvents:UIControlEventValueChanged];
    self.redAmount.userInteractionEnabled = NO;
    self.greenAmount.userInteractionEnabled = NO;
    self.blueAmount.userInteractionEnabled = NO;
    self.greenSlider.superview.userInteractionEnabled = YES;
    [self.greenSlider.superview addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(expandSliders:)]];
    self.redSlider.maximumTrackTintColor = self.greenSlider.maximumTrackTintColor = self.blueSlider.maximumTrackTintColor = [UIColor whiteColor];
    [self.redSlider addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapOnSlider:)]];
    [self.greenSlider addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapOnSlider:)]];
    [self.blueSlider addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapOnSlider:)]];
    
    self.scrollView.delegate=self;
    self.scrollView.maximumZoomScale=8;
    self.scrollView.minimumZoomScale=.03;
    self.scrollView.bouncesZoom=NO;
    self.scrollView.bounces=YES;
    self.scrollView.isAccessibilityElement = YES;
    self.scrollView.accessibilityLabel = @"Image scroll view";
    self.scrollView.accessibilityHint = @"Double tap for center color";
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(analyzeTap:)];
    [self.imageCoverView addGestureRecognizer:tap];
    [self.imageCoverView setIsAccessibilityElement:YES];
    
    self.nameLabel.textAlignment=NSTextAlignmentCenter;
    self.nameLabel.accessibilityLabel = @"Color selected";
    self.nameLabel.accessibilityHint = @"Double tap to search colors";
    self.nameLabel.layer.borderColor = [UIColor darkGrayColor].CGColor;
    self.nameLabel.layer.borderWidth = 2;
    self.nameLabel.font = [UIFont fontWithName:@"Futura-Medium" size:26];
    self.nameLabel.userInteractionEnabled = NO;
    
    
#ifdef WHEEL
    UIGestureRecognizer *rotation = [[UIRotationGestureRecognizer alloc] initWithTarget:self action:@selector(wheel:)];
    [self.imageCoverView addGestureRecognizer:rotation];
#endif
    UIGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPress:)];
    [self.imageCoverView addGestureRecognizer:longPress];
    
    [super viewDidLoad];
    UIImage *newImage = [ColorImageDownloader getImageNamed:CURRENT_IMAGE_NAME];
    if (!newImage) newImage = [UIImage imageNamed:@"ColorIcon"];
    self.image=newImage;
    self.redAmount.progress=self.redSlider.value = 1;
    self.redAmount.accessibilityLabel = self.redSlider.accessibilityLabel = @"Red component";
    self.greenAmount.progress=self.greenSlider.value=1;
    self.greenAmount.accessibilityLabel = self.greenSlider.accessibilityLabel =  @"Green component";
    self.blueAmount.progress=self.blueSlider.value=1;
    self.blueAmount.accessibilityLabel = self.blueSlider.accessibilityLabel = @"Blue component";
    // self.redLabel.accessibilityLabel = @"Red component";
    // self.greenLabel.accessibilityLabel = @"Green component";
    // self.blueLabel.accessibilityLabel = @"Blue component";
    [self sliderMoved:nil];
    
    self.imageDrawView.frame = self.scrollView.frame;
}

- (void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    [self applySafeAreaInsets];
}

// The storyboards use fixed frames, so shift the header and toolbar out of the notch / home indicator.
- (void)applySafeAreaInsets
{
    UIEdgeInsets safe = self.view.safeAreaInsets;
    CGFloat top = MAX(0, safe.top - 20);
    CGFloat bottom = safe.bottom;
    CGFloat dTop = top - self.appliedSafeInsets.top;
    CGFloat dBottom = bottom - self.appliedSafeInsets.bottom;
    if (dTop == 0 && dBottom == 0) return;
    self.appliedSafeInsets = UIEdgeInsetsMake(top, 0, bottom, 0);
    UIView *header = self.nameLabel.superview;
    UIView *toolbar = self.cameraButton.superview;
    header.frame = CGRectOffset(header.frame, 0, dTop);
    toolbar.frame = CGRectOffset(toolbar.frame, 0, -dBottom);
    CGRect f = self.scrollView.frame;
    self.scrollView.frame = CGRectMake(f.origin.x, f.origin.y + dTop, f.size.width, f.size.height - dTop - dBottom);
    self.imageDrawView.frame = self.scrollView.frame;
}

+ (NSArray *)colorRed:(double)red green:(double)green blue:(double)blue
{
    if ((red>1)||(green>1)||(blue>1)) {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red/255], [NSNumber numberWithDouble:green/255], [NSNumber numberWithDouble:blue/255], nil];
    } else {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red], [NSNumber numberWithDouble:green], [NSNumber numberWithDouble:blue], nil];
    }
}

- (IBAction)sliderMoved:(UISlider *)sender{
    self.imageDrawView.drawCrosshairs=NO;
    [self displayColor:[UIColor colorWithRed:self.redSlider.value green:self.greenSlider.value blue:self.blueSlider.value alpha:1]];
}

- (void)switchChanged:(UISwitch *)sender
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:![self.class colorBlind]] forKey:@"ColorBlind"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)dismissVC {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)help:(id)sender
{
    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor=[UIColor blackColor];
    
    //if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) vc.title=@"Info";
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:vc];
    navcon.navigationBar.barStyle=UIBarStyleBlack;
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismissVC)];
    vc.navigationItem.rightBarButtonItem = backButton;
    vc.title = @"Color Identifier";
    CGRect webViewFrame = self.view.bounds;
    //webViewFrame.size.height-=[[navcon navigationBar] bounds].size.height;
    WKWebView *webView = [[WKWebView alloc] initWithFrame:webViewFrame configuration:[[WKWebViewConfiguration alloc] init]];
    webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    webView.accessibilityIdentifier = @"helpWebView";
    vc.view.backgroundColor=[UIColor blackColor];
    webView.navigationDelegate = self;
    webView.opaque = NO;
    webView.backgroundColor = [UIColor clearColor];
    NSString *path = [[NSBundle mainBundle] pathForResource:@"help.html" ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"TO_REPLACE" withString:[self aboutColorString]];
    [webView loadHTMLString:htmlString baseURL:baseURL];
    [vc.view addSubview:webView];
    [self presentViewController:navcon animated:YES completion:nil];
}

// from http://stackoverflow.com/questions/2899699/uiwebview-open-links-in-safari
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler
{
    if (navigationAction.navigationType == WKNavigationTypeLinkActivated && navigationAction.request.URL) {
        [[UIApplication sharedApplication] openURL:navigationAction.request.URL options:@{} completionHandler:nil];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    decisionHandler(WKNavigationActionPolicyAllow);
}

static NSString *hexForVal(int val)
{
    NSString *(^hexDigit)(int) = ^(int v) {
        return @[@"0", @"1", @"2", @"3", @"4", @"5", @"6", @"7", @"8", @"9", @"A", @"B", @"C", @"D", @"E", @"F"][v];
    };
    return [hexDigit(val / 16) stringByAppendingString:hexDigit(val % 16)];
}

// input percentage like 35.3 for 35%
// input >= 100 will be 100%
// does not use scientific notation
// rounds to two significant figures, with no trailing zeroes
static NSString *formatPercent(CGFloat val)
{
    double startVal = val;
    if ((int)round(val) >= 100)
    {
        return @"100%";
    }
    if (val <= 0) {
        return @"0%";
    }
    // bring up to double digits by multiplying by ten until there is a double digit number
    int order = 0;
    while (val < 10) {
        val *= 10;
        order++;
    }
    if (order > 20) {
        return @"&asymp;0%";
    }
    int rounded = round(val);
    NSMutableString *percent = [NSMutableString string];
    for (int i = 0; i < order - 1; i++) {
        [percent appendString:@"0"];
    }
    [percent appendFormat:@"%d", rounded / 10];
    if (rounded % 10 || order == 0) {
        [percent appendFormat:@"%d", rounded % 10];
    }
    if (percent.length >= 2 && order) {
        [percent insertString:@"." atIndex:1];
    }
    [percent appendString:@"%"];
    NSLog(@"%g%% = %@", startVal, percent);
    return [percent copy];
}

- (NSString *)aboutColorString
{
    if (!self.displayedColor) {
        return @"";
    }
    NSMutableString *str = [NSMutableString string];
    [str appendString:@"<h2>About this Color</h2>"];
    UIColor *color = self.displayedColor;
    CGFloat hue;
    CGFloat saturation;
    CGFloat brightness;
    CGFloat alpha;
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [color getHue:&hue saturation:&saturation brightness:&brightness alpha:NULL];
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    int r = round(red*255);
    int g = round(green*255);
    int b = round(blue*255);
    NSMutableString *hex = [@"#" mutableCopy];
    [hex appendString:hexForVal(r)];
    [hex appendString:hexForVal(g)];
    [hex appendString:hexForVal(b)];
    if (r == 255 && g==255 && b==255) {
        // this could be the initial condition, and anyway it's white. not much color info to be had
        return @"";
    }
    [str appendFormat:@"<div style=\"background-color: %@;color: %@;\" ><p width='100%%'>invisible<br />text</p></div>", [hex copy], [hex copy]];
    [str appendString:@"<table>"];
    [str appendString:[NSString stringWithFormat:@"<tr><td>RGB</td><td>(%@, %@, %@)</td></tr><tr><td>RGB</td><td>(%d, %d, %d)</td></tr>", formatPercent(red*100), formatPercent(green*100), formatPercent(blue*100), r, g, b]];
    [str appendString:[NSString stringWithFormat:@"<tr><td>Hue</td><td>%@</td></tr><tr><td>Saturation</td><td>%@</td></tr><tr><td>Brightness</td><td>%@</td></tr><tr><td>Hex</td><td>%@</td></tr>", formatPercent(hue*100), formatPercent(saturation*100), formatPercent(brightness*100), [hex copy]]];
    [str appendString:@"</table>"];
    NSDictionary *names = [self.displayedColor likelyNames];
    NSMutableArray *namesAndValues = [NSMutableArray array];
    double sum = 0;
    for (NSString *name in names) {
        sum += [names[name] doubleValue];
    }
    for (NSString *name in names) {
        [namesAndValues addObject:@[name, @([names[name] doubleValue]/sum)]];
    }
    [namesAndValues sortUsingComparator:^NSComparisonResult(NSArray *obj1, NSArray *obj2) {
        if ([obj1[1] doubleValue] > [obj2[1] doubleValue]) {
            return NSOrderedAscending;
        }
        return NSOrderedDescending;
    }];
    [str appendString:@"<p>Probability for each name<sup>1</sup>:</p><ol>"];
    for (int i = 0; i < namesAndValues.count; i++) {
        [str appendString:[NSString stringWithFormat:@"<li>%@: %@</li>", namesAndValues[i][0], formatPercent(100*[namesAndValues[i][1] doubleValue])]];
    }
    [str appendString:@"</ol>"];
    [str appendString:@"<p><sup>1</sup>Probabilities were found using a machine learning algorithm, specifically multiclass logistic regression using one-vs-rest divisions. Then the individual probabilities are normalized so their sum is 100%. Features used are fractional red, green, blue, hue, saturation, and brightness, along with quadratic features in RGB and HSB.</p>"];
    return [str copy];
}

- (void)wheel:(UIRotationGestureRecognizer *)rotation {
    if (!presentedWheel) {
        //NSLog(@"rotation: %g", (double)rotation.rotation);
        if ((rotation.rotation>2)||(rotation.rotation<-2)) {
            presentedWheel=YES;
            [self performSegueWithIdentifier:@"Wheel" sender:rotation];
            rotation.rotation = 0;
        }
    }
}

- (void)viewWillAppear:(BOOL)animated
{
    /*[[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(announcementFinished:)
                                                 name:UIAccessibilityAnnouncementDidFinishNotification
                                               object:nil];*/
    presentedWheel=NO;
    [super viewWillAppear:animated];
    
    self.cameraButton.accessibilityLabel = @"Camera Button";
    self.cameraButton.accessibilityHint = @"Double tap to open camera";
    self.libraryButton.accessibilityLabel = @"Library Button";
    self.libraryButton.accessibilityHint = @"Double tap to open photo library";
    
    // NSLog(@"Futura Fonts: %@", [UIFont fontNamesForFamilyName:@"Futura"]);
    for (UILabel *label in self.view.subviews)
    {
        if ([label respondsToSelector:@selector(setFont:)])
        {
            label.font = [UIFont fontWithName:@"Futura-Medium" size:label.font.pointSize];
        }
    }
}

- (void)viewDidAppear:(BOOL)animated
{
    [self.scrollView flashScrollIndicators];
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    //[[NSNotificationCenter defaultCenter] removeObserver:self];
    [super viewWillDisappear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskPortrait | UIInterfaceOrientationMaskPortraitUpsideDown;
}

@end
