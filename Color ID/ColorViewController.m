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
#import "ColorCameraSamplerViewController.h"

//#define WHEEL

@interface ColorViewController () <ColorSearchDelegate, ColorSamplerDelegate, UIWebViewDelegate, CameraSamplerDelegate> {
    BOOL presentedWheel;
}
@property BOOL presentingAlert;
@property double zoomScaleAtTap;

@property (strong) UIColor *displayedColor;

@property ColorImage *imageColorFinder;

@property NSArray *persistentDetailObjects; // this needs to be here to persist
//@property BOOL shouldSayColorSoon;

@end

@implementation ColorViewController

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
}

- (void)cameraSamplerTookPhoto:(UIImage *)image
{
    [self imagePicked:image];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)openCamera:(id)sender
{
    [self performSegueWithIdentifier:@"Camera" sender:sender];
}

- (void)setDetailObjects:(NSArray *)detailObjects
{
    if (!self.persistentDetailObjects) {
        self.persistentDetailObjects = detailObjects;
    }
}

- (NSArray *)detailObjects
{
    return self.persistentDetailObjects;
}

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

- (void)setDetailObject:(id)detailObject forIndexPath:(NSIndexPath *)indexPath
{
    NSMutableArray *details = [self.persistentDetailObjects mutableCopy];
    details[indexPath.row] = detailObject;
    self.persistentDetailObjects = details;
    [self.currentlyDisplayedSampler setDetailObject:detailObject forIndexPath:indexPath];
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
}

@synthesize imageView;

- (UIImage *)image
{
    return self.imageView.image;
}

#define CURRENT_IMAGE_NAME @"current_image"

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    UIImage *newImage = [info objectForKey:UIImagePickerControllerEditedImage];
    if (!newImage) newImage = [info objectForKey:UIImagePickerControllerOriginalImage];
    // store it locally. this way it will be in nice png format (I noticed downloaded sample images work better than camera images, so this is a hack)
    [self imagePicked:newImage];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePicked:(UIImage *)image
{
    [ColorImageDownloader storeImage:image named:CURRENT_IMAGE_NAME];
    self.image = [ColorImageDownloader getImageNamed:CURRENT_IMAGE_NAME];
}

@synthesize selectImageButton=_selectImageButton;

- (void)showPhotoSampler {
    [self performSegueWithIdentifier:@"Sample" sender:self];
}

- (void)pickerForSourceType:(UIImagePickerControllerSourceType)sourceType
{
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    BOOL inPopover = UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad;
    picker.sourceType = sourceType;
    if (sourceType == UIImagePickerControllerSourceTypeCamera) {
        inPopover=NO;
    }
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

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    self.presentingAlert = NO;
    if (buttonIndex == actionSheet.cancelButtonIndex) return;
    [self performSelector:@selector(choosePhotoWithChooserType:) withObject:[actionSheet buttonTitleAtIndex:buttonIndex] afterDelay:0.1];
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

//#define DATA_ENTRY

- (IBAction)setColorImage:(UIButton *)sender
{
    if (self.presentingAlert)return;
    [sender setTitle:@"Change Picture" forState:UIControlStateNormal];
    NSMutableDictionary *options = [NSMutableDictionary dictionaryWithCapacity:8];
    int index = 0;
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        options[@(index++)]=@"Camera";
    }
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) {
        options[@(index++)]=@"Photo Library";
    } else if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeSavedPhotosAlbum]) {
        options[@(index++)]=@"Saved Photos Album";
    }
    options[@(index++)]=@"Sample Photos";
#ifdef DATA_ENTRY
    options[@(index++)]=@"Collect Data";
#endif
    if (options.count==0) {
        self.presentingAlert = YES;
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"No Sources Available" message:@"Allow access to camera or photo library from settings" preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {}];
        [alert addAction:cancelAction];
        [self presentViewController:alert animated:YES completion:nil];
    } else if (options.count == 1) {
        [self choosePhotoWithChooserType:options.allValues.lastObject];
    } else {
        self.presentingAlert = YES;
        UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Select Source" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:options[@(0)], options[@(1)], options[@(2)], options[@(3)], options[@(4)], options[@(5)], options[@(6)], options[@(7)], nil];
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            [actionSheet showFromRect:self.selectImageButton.frame inView:self.view animated:YES];
        } else {
            [actionSheet showInView:self.view];
        }
    }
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

- (void)displayColor:(UIColor *)color
{
    self.displayedColor = color;
    self.nameLabel.backgroundColor = color;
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
    self.greenLabel.text=[NSString stringWithFormat:@"%d", (int)round(green*100)];
    self.redLabel.text=[NSString stringWithFormat:@"%d", (int)round(red*100)];
    self.blueLabel.text = [NSString stringWithFormat:@"%d", (int)round(blue*100)];
    self.greenLabel.accessibilityValue = self.greenLabel.text=[self.greenLabel.text stringByAppendingString:@"%"];
    self.redLabel.accessibilityValue = self.redLabel.text=[self.redLabel.text stringByAppendingString:@"%"];
    self.blueLabel.accessibilityValue = self.blueLabel.text=[self.blueLabel.text stringByAppendingString:@"%"];
    if (brightness>.5) self.nameLabel.textColor=[UIColor blackColor];
    else self.nameLabel.textColor=[UIColor whiteColor];
    self.nameLabel.accessibilityValue = self.nameLabel.text = [color name];
    //[self performSelector:@selector(afterVoiceover) withObject:nil afterDelay:8];
    
    self.cameraButton.accessibilityLabel = @"Camera Button";
    self.cameraButton.accessibilityHint = @"Double tap to open camera";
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

- (void)searchColors:(id)sender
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
    self.scrollView.clipsToBounds=YES;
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

- (void)viewDidLoad
{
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
    self.nameLabel.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.nameLabel.layer.borderWidth = 2;
    // NSArray *markers = [UIFont fontNamesForFamilyName:@"Marker Felt"];
    self.nameLabel.font = [UIFont fontWithName:@"MarkerFelt-Wide" size:26];
    self.nameLabel.userInteractionEnabled = YES;
    [self.nameLabel addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(searchColors:)]];
    
#ifdef WHEEL
    UIGestureRecognizer *rotation = [[UIRotationGestureRecognizer alloc] initWithTarget:self action:@selector(wheel:)];
    [self.imageCoverView addGestureRecognizer:rotation];
#endif
    UIGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPress:)];
    [self.imageCoverView addGestureRecognizer:longPress];
    
    [super viewDidLoad];
    UIImage *newImage = [ColorImageDownloader getImageNamed:CURRENT_IMAGE_NAME];
    if (!newImage) newImage = [UIImage imageNamed:@"ColorIcon.png"];
    self.image=newImage;
    self.redSlider.value=0;
    self.redSlider.accessibilityLabel = @"Red slider";
    self.greenSlider.value=0;
    self.greenSlider.accessibilityLabel = @"Green slider";
    self.blueSlider.value=0;
    self.blueSlider.accessibilityLabel = @"Blue slider";
    self.redLabel.accessibilityLabel = @"Red component";
    self.greenLabel.accessibilityLabel = @"Green component";
    self.blueLabel.accessibilityLabel = @"Blue component";
    [self sliderMoved:nil];
    
    self.selectImageButton.backgroundColor = [UIColor colorWithWhite:0.2 alpha:1];
    self.selectImageButton.layer.cornerRadius = 10;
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
    
    //if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) vc.title=@"Info";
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
    vc.view.backgroundColor=[UIColor blackColor];
    webView.delegate = self;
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
    //[navcon.navigationBar addSubview:colorSwitch];
    //[navcon.navigationBar addSubview:colorLabel];
    [self presentViewController:navcon animated:YES completion:nil];
}

// from http://stackoverflow.com/questions/2899699/uiwebview-open-links-in-safari
-(BOOL) webView:(UIWebView *)inWeb shouldStartLoadWithRequest:(NSURLRequest *)inRequest navigationType:(UIWebViewNavigationType)inType {
    if ( inType == UIWebViewNavigationTypeLinkClicked ) {
        [[UIApplication sharedApplication] openURL:[inRequest URL]];
        return NO;
    }
    
    return YES;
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
static NSString *formatPercent(double val)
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
    [color getCustomHue:&hue saturation:&saturation lightness:&brightness];
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    int r = round(red*255);
    int g = round(green*255);
    int b = round(blue*255);
    NSMutableString *hex = [@"#" mutableCopy];
    [hex appendString:hexForVal(r)];
    [hex appendString:hexForVal(g)];
    [hex appendString:hexForVal(b)];
    if (r == 0 && g == 0 && b == 0) {
        // this could be the initial condition, and anyway it's black. not much color info to be had
        return @"";
    }
    [str appendFormat:@"<div style=\"background-color: %@;color: %@;\" ><p width='100%%'>invisible<br />text</p></div>", [hex copy], [hex copy]];
    [str appendString:@"<table>"];
    [str appendString:[NSString stringWithFormat:@"<tr><td>RGB</td><td>(%@, %@, %@)</td></tr><tr><td>RGB</td><td>(%d, %d, %d)</td></tr>", formatPercent(red*100), formatPercent(green*100), formatPercent(blue*100), r, g, b]];
    [str appendString:[NSString stringWithFormat:@"<tr><td>Hue</td><td>%@</td></tr><tr><td>Saturation</td><td>%@</td></tr><tr><td>Lightness</td><td>%@</td></tr><tr><td>Hex</td><td>%@</td></tr>", formatPercent(hue*100), formatPercent(saturation*100), formatPercent(brightness*100), [hex copy]]];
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
    [str appendString:@"<p><sup>1</sup>Probabilities were found using a machine learning algorithm, specifically multiclass logistic regression using one-vs-rest divisions. Then the individual probabilities are normalized so their sum is 100%. Features used are fractional red, green, blue, hue, saturation, and lightness.</p>"];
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

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return (interfaceOrientation==UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);//YES;//(interfaceOrientation != UIInterfaceOrientationPortraitUpsideDown);
}

@end
