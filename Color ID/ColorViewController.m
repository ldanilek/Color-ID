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
#import "UIImage+Color.h"
#import "ColorCollectDataViewController.h"

//#define WHEEL

@interface ColorViewController () <ColorSearchDelegate> {
    BOOL presentedWheel;
}
@property double zoomScaleAtTap;
@end

@implementation ColorViewController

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

@synthesize imageView;

- (UIImage *)image
{
    return self.imageView.image;
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    UIImage *newImage = [info objectForKey:UIImagePickerControllerEditedImage];
    if (!newImage) newImage = [info objectForKey:UIImagePickerControllerOriginalImage];
    self.image=newImage;
    [self dismissViewControllerAnimated:YES completion:nil];
}

@synthesize selectImageButton=_selectImageButton;

- (void)pickerForCamera:(BOOL)camera
{
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    BOOL inPopover = YES;
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]&&camera) {
        picker.sourceType=UIImagePickerControllerSourceTypeCamera;
        inPopover=NO;
    } else if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) {
        picker.sourceType=UIImagePickerControllerSourceTypePhotoLibrary;
    } else {
        picker.sourceType=UIImagePickerControllerSourceTypeSavedPhotosAlbum;
    }
    inPopover = inPopover && UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad;
    //picker.allowsEditing=YES; // if yes, this will allow resize and crop, but in some cases some cropping is mandatory, so this isn't good
    picker.delegate=self;
    if (inPopover) {
        picker.contentSizeForViewInPopover = CGSizeMake(100, 200);
        self.popover = [[UIPopoverController alloc] initWithContentViewController:picker];
        [self.popover presentPopoverFromRect:self.selectImageButton.frame inView:self.view permittedArrowDirections:UIPopoverArrowDirectionDown animated:YES];
    } else {
        [self presentViewController:picker animated:YES completion:nil];
    }
}

- (void)collectData {
    ColorCollectDataViewController *collect = [[ColorCollectDataViewController alloc] init];
    [self presentViewController:collect animated:YES completion:nil];
}

@synthesize popover=_popover;

@synthesize nameField;

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex==0) {
        [self pickerForCamera:YES];
    } else if (buttonIndex == 1) {
        [self pickerForCamera:NO];
    } else if (buttonIndex == 2) {
        [self collectData];
    } else {
        [actionSheet dismissWithClickedButtonIndex:3 animated:YES];
    }
}

//#define DATA_ENTRY

- (IBAction)setColorImage:(UIButton *)sender
{
    [sender setTitle:@"Change Picture" forState:UIControlStateNormal];
#ifndef DATA_ENTRY
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
#endif
        NSString *additionalButton;
#ifdef DATA_ENTRY
        additionalButton=@"Collect Data";
#endif
        UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Select Source" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Camera", @"Photo Library", additionalButton, nil];
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            [actionSheet showFromRect:self.selectImageButton.frame inView:self.view animated:YES];
        } else {
            [actionSheet showInView:self.view];
        }
#ifndef DATA_ENTRY
    } else {
        [self pickerForCamera:NO]; //if camera is not available, just present the picker for the photo library
    }
#endif
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Release any cached data, images, etc that aren't in use.
}

@synthesize imageCoverView;

- (void)analyzeTap:(UITapGestureRecognizer *)tap
{
    if (CGRectContainsPoint(self.imageView.frame, [tap locationInView:self.imageView.superview])) {
        CGPoint point = [tap locationInView:self.imageView];
        self.imageDrawView.locationOfInterest=[tap locationInView:self.imageDrawView];
        self.imageDrawView.drawCrosshairs=YES;
        UIColor *color = [self.imageView.image pixelColorAtPoint:point];
        self.imageDrawView.colorAtPoint = color;
        [self displayColor:color];
    }
    
}

- (void)displayColor:(UIColor *)color
{
    self.nameField.backgroundColor = color;
    CGFloat hue;
    CGFloat saturation;
    CGFloat brightness;
    CGFloat alpha;
    CGFloat red;
    CGFloat green;
    CGFloat blue;
    [color getHue:&hue saturation:&saturation brightness:&brightness alpha:&alpha];
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    self.greenSlider.value=green;
    self.redSlider.value=red;
    self.blueSlider.value=blue;
    self.greenLabel.text=[NSString stringWithFormat:@"%d", (int)(green*100)];
    self.redLabel.text=[NSString stringWithFormat:@"%d", (int)(red*100)];
    self.blueLabel.text = [NSString stringWithFormat:@"%d", (int)(blue*100)];
    self.greenLabel.text=[self.greenLabel.text stringByAppendingString:@"%"];
    self.redLabel.text=[self.redLabel.text stringByAppendingString:@"%"];
    self.blueLabel.text=[self.blueLabel.text stringByAppendingString:@"%"];
    if (brightness>.5) nameField.textColor=[UIColor blackColor];
    else nameField.textColor=[UIColor whiteColor];
    nameField.text = [color name];
}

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
    }
}

- (void)dismiss {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    [self performSegueWithIdentifier:@"Search Color" sender:textField];
    
    return NO;
}

+ (BOOL)colorBlind
{
    return YES;//[[[NSUserDefaults standardUserDefaults] objectForKey:@"ColorBlind"] boolValue];
}

#pragma mark - View lifecycle

- (void)setImage:(UIImage *)image {
    self.scrollView.zoomScale = 1;
    self.imageDrawView.drawCrosshairs=NO;
    self.scrollView.clipsToBounds=YES;
    self.imageView.image=image;
    self.imageCoverView.frame=CGRectMake(0, 0, image.size.width, image.size.height);
    self.imageView.frame=self.imageCoverView.bounds;
    self.scrollView.contentSize=self.imageCoverView.bounds.size;
    self.scrollView.contentOffset = CGPointMake(MAX(0, (self.scrollView.contentSize.width-self.scrollView.bounds.size.width)/2), MAX(0, (self.scrollView.contentSize.height-self.scrollView.bounds.size.height)/2));
    [self scrollViewDidScroll:self.scrollView];
    [self scrollViewDidEndZooming:self.scrollView withView:self.imageCoverView atScale:self.scrollView.zoomScale];
}

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    //self.imageDrawView.drawCrosshairs=NO;
    return self.imageCoverView;
}

- (void)scrollViewDidEndZooming:(UIScrollView *)scrollView withView:(UIView *)view atScale:(CGFloat)scale {
    BOOL shouldDraw = self.imageDrawView.drawCrosshairs;
    self.imageDrawView.drawCrosshairs=NO;
    [UIView animateWithDuration:0.2 animations:^{
        //center when scrolled too big
        float offsetX = MAX((scrollView.bounds.size.width-scrollView.contentSize.width)/2, 0);
        float offsetY = MAX((scrollView.bounds.size.height-scrollView.contentSize.height)/2, 0);
        self.imageCoverView.center = CGPointMake(scrollView.contentSize.width*0.5+offsetX, scrollView.contentSize.height*0.5+offsetY);
        self.imageDrawView.offsetDueToCentering = CGPointMake(offsetX, offsetY);
    } completion:^(BOOL finished) {
        self.imageDrawView.drawCrosshairs = shouldDraw;
    }];
    
}

- (void)scrollViewDidZoom:(UIScrollView *)scrollView {
    self.imageDrawView.zoomScaleOfImageView = scrollView.zoomScale;
    self.imageDrawView.offsetOfImageView=scrollView.contentOffset;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    /*
    CGPoint point = [scrollView.pinchGestureRecognizer locationInView:self.imageDrawView];
    double scale = [scrollView.pinchGestureRecognizer scale];
    NSLog(@"Scale %g", scale);
    [self.imageDrawView zoom:scale aroundPoint:point];
     */
    self.imageDrawView.offsetOfImageView=scrollView.contentOffset;
}

- (void)viewDidLoad
{
    self.scrollView.delegate=self;
    self.scrollView.maximumZoomScale=8;
    self.scrollView.minimumZoomScale=.03;
    self.scrollView.bouncesZoom=NO;
    self.scrollView.bounces=YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(analyzeTap:)];
    [self.imageCoverView addGestureRecognizer:tap];
#ifdef WHEEL
    UIGestureRecognizer *rotation = [[UIRotationGestureRecognizer alloc] initWithTarget:self action:@selector(wheel:)];
    [self.imageCoverView addGestureRecognizer:rotation];
#endif

    [super viewDidLoad];
    UIImage *newImage = [UIImage imageNamed:@"ColorIcon.png"];
    self.image=newImage;
    self.redSlider.value=0;
    self.greenSlider.value=0;
    self.blueSlider.value=0;
    [self sliderMoved:nil];
}

+ (NSArray *)colorRed:(double)red green:(double)green blue:(double)blue
{
    if ((red>1)||(green>1)||(blue>1)) {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red/255], [NSNumber numberWithDouble:green/255], [NSNumber numberWithDouble:blue/255], nil];
    } else {
        return [NSArray arrayWithObjects:[NSNumber numberWithDouble:red], [NSNumber numberWithDouble:green], [NSNumber numberWithDouble:blue], nil];
    }
}


@synthesize blueLabel, blueSlider, greenLabel, greenSlider, redLabel, redSlider;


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
    
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) vc.title=@"Info";
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:vc];
    navcon.navigationBar.barStyle=UIBarStyleBlackOpaque;
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismissVC)];
    vc.navigationItem.rightBarButtonItem = backButton;
    vc.title = @"Color Identifier";
    UILabel *colorLabel = [[UILabel alloc] initWithFrame:CGRectMake(20,5, 175, 30)];
    colorLabel.text=@"Simple Colors Only:";
    colorLabel.textColor=[UIColor whiteColor];
    colorLabel.backgroundColor=[UIColor clearColor];
    UISwitch *colorSwitch =[[UISwitch alloc] initWithFrame:CGRectMake(180, 5, 40, 30)];
    [colorSwitch setOn:[self.class colorBlind]];
    [colorSwitch addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    CGRect webViewFrame = self.view.bounds;
    //webViewFrame.size.height-=[[navcon navigationBar] bounds].size.height;
    UIWebView *webView = [[UIWebView alloc] initWithFrame:webViewFrame];
    webView.backgroundColor=[UIColor blackColor];
    NSString *path = [[NSBundle mainBundle] pathForResource:@"help.html" ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    [webView loadHTMLString:htmlString baseURL:baseURL];
    [vc.view addSubview:webView];
    //[navcon.navigationBar addSubview:colorSwitch];
    //[navcon.navigationBar addSubview:colorLabel];
    [self presentViewController:navcon animated:YES completion:nil];
}


- (void)viewDidUnload
{
    self.redLabel=nil;
    self.blueLabel=nil;
    self.greenLabel=nil;
    self.blueSlider=nil;
    self.greenSlider=nil;
    self.redSlider=nil;
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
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
    presentedWheel=NO;
#ifdef __IPHONE_6_0
    self.nameField.textAlignment=NSTextAlignmentCenter;
#endif
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated
{
    [self.scrollView flashScrollIndicators];
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
	[super viewWillDisappear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
	[super viewDidDisappear:animated];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return (interfaceOrientation==UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);//YES;//(interfaceOrientation != UIInterfaceOrientationPortraitUpsideDown);
}

@end
