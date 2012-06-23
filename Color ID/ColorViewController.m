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

@interface ColorViewController () <ColorSearchDelegate>

@end

@implementation ColorViewController

- (void)colorSearch:(ColorNamePickerViewController *)search pickedColor:(NSString *)colorSearchName {
    UIColor *color = [UIColor colorNamed:colorSearchName];
    [self displayColor:color];
    [self dismissModalViewControllerAnimated:YES];
}

@synthesize image;
@synthesize imageView;

- (UIImage *)image
{
    return self.imageView.image;
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    UIImage *newImage = [info objectForKey:UIImagePickerControllerEditedImage];
    if (!newImage) newImage = [info objectForKey:UIImagePickerControllerOriginalImage];
    //double convertWidthToHeight = newImage.size.height/newImage.size.width;
    //double width =[[UIScreen mainScreen] bounds].size.width;
    self.imageView.image=newImage;
    self.imageCoverView.frame=CGRectMake(0, 0, newImage.size.width, newImage.size.height);//CGRectMake(0, 0, width, width*convertWidthToHeight);
    self.imageView.frame=self.imageCoverView.bounds;
    self.scrollView.contentSize=self.imageCoverView.bounds.size;
    //self.imageCoverView.contentSize=self.imageView.frame.size;
#if BETA_TESTING
    [TestFlight passCheckpoint:@"Took or chose picture"];
#endif
    [self dismissModalViewControllerAnimated:YES];
}

@synthesize scrollView;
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
    picker.allowsEditing=YES;
    picker.delegate=self;
    if (inPopover) {
        picker.contentSizeForViewInPopover = CGSizeMake(100, 200);
        self.popover = [[UIPopoverController alloc] initWithContentViewController:picker];
        [self.popover presentPopoverFromRect:self.selectImageButton.frame inView:self.view permittedArrowDirections:UIPopoverArrowDirectionDown animated:YES];
    } else {
        [self presentModalViewController:picker animated:YES];
    }
}

@synthesize popover=_popover;

@synthesize nameField;

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex==0) {
        [self pickerForCamera:YES];
    } else if (buttonIndex == 1) {
        [self pickerForCamera:NO];
    } else {
        [actionSheet dismissWithClickedButtonIndex:3 animated:YES];
    }
}

- (IBAction)setColorImage:(UIButton *)sender
{
    [sender setTitle:@"Change Picture" forState:UIControlStateNormal];
    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Select Source" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Camera", @"Photo Library", nil];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        [actionSheet showFromRect:self.selectImageButton.frame inView:self.view animated:YES];
    } else {
        [actionSheet showInView:self.view];
    }
}

+ (UIColor*) getPixelColorAtLocation:(CGPoint)point inImage:(UIImage *)colorImage{
	UIColor* color = nil;
	CGImageRef inImage = colorImage.CGImage;
    
    CGFloat x = 1.0;
    if ([colorImage respondsToSelector:@selector(scale)]) x = colorImage.scale;
	// Create off screen bitmap context to draw the image into. Format ARGB is 4 bytes for each pixel: Alpa, Red, Green, Blue
	CGContextRef cgctx = [self.class createARGBBitmapContextFromImage:inImage];
	if (cgctx == NULL) { return nil; /* error */ }
    
    size_t w = CGImageGetWidth(inImage);
	size_t h = CGImageGetHeight(inImage);
	CGRect rect = {{0,0},{w,h}}; 
    
	// Draw the image to the bitmap context. Once we draw, the memory
	// allocated for the context for rendering will then contain the
	// raw image data in the specified color space.
	CGContextDrawImage(cgctx, rect, inImage); 
    
	// Now we can get a pointer to the image data associated with the bitmap
	// context.
	unsigned char* data = CGBitmapContextGetData (cgctx);
	if (data != NULL) {
		//offset locates the pixel in the data from x,y.
		//4 for 4 bytes of data per pixel, w is width of one row of data.
		int offset = 4*((w*round(point.y))+round(point.x))*x;
		int alpha =  data[offset];
		int red = data[offset+1];
		int green = data[offset+2];
		int blue = data[offset+3];
		NSLog(@"offset: %i colors: RGB A %i %i %i  %i",offset,red,green,blue,alpha);
		color = [UIColor colorWithRed:(red/255.0f) green:(green/255.0f) blue:(blue/255.0f) alpha:(alpha/255.0f)];
	}
    
	// When finished, release the context
	CGContextRelease(cgctx);
	// Free image data memory for the context
	if (data) { free(data); }
    
	return color;
}

+ (CGContextRef)createARGBBitmapContextFromImage:(CGImageRef)inImage {
    
	CGContextRef    context = NULL;
	CGColorSpaceRef colorSpace;
	void *          bitmapData;
	int             bitmapByteCount;
	int             bitmapBytesPerRow;
    
	// Get image width, height. We'll use the entire image.
	size_t pixelsWide = CGImageGetWidth(inImage);
	size_t pixelsHigh = CGImageGetHeight(inImage);
    
	// Declare the number of bytes per row. Each pixel in the bitmap in this
	// example is represented by 4 bytes; 8 bits each of red, green, blue, and
	// alpha.
	bitmapBytesPerRow   = (pixelsWide * 4);
	bitmapByteCount     = (bitmapBytesPerRow * pixelsHigh);
    
	// Use the generic RGB color space.
	colorSpace = CGColorSpaceCreateDeviceRGB();
	if (colorSpace == NULL)
	{
		fprintf(stderr, "Error allocating color space\n");
		return NULL;
	}
    
	// Allocate memory for image data. This is the destination in memory
	// where any drawing to the bitmap context will be rendered.
	bitmapData = malloc( bitmapByteCount );
	if (bitmapData == NULL)
	{
		fprintf (stderr, "Memory not allocated!");
		CGColorSpaceRelease( colorSpace );
		return NULL;
	}
    
	// Create the bitmap context. We want pre-multiplied ARGB, 8-bits
	// per component. Regardless of what the source image format is
	// (CMYK, Grayscale, and so on) it will be converted over to the format
	// specified here by CGBitmapContextCreate.
	context = CGBitmapContextCreate (bitmapData,
									 pixelsWide,
									 pixelsHigh,
									 8,      // bits per component
									 bitmapBytesPerRow,
									 colorSpace,
									 kCGImageAlphaPremultipliedFirst);
	if (context == NULL)
	{
		free (bitmapData);
		fprintf (stderr, "Context not created!");
	}
    
	// Make sure and release colorspace before returning
	CGColorSpaceRelease( colorSpace );
    
	return context;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Release any cached data, images, etc that aren't in use.
}

@synthesize imageCoverView;

- (void)analyzeTap:(UITapGestureRecognizer *)tap
{
    if (CGRectContainsPoint(self.imageView.frame, [tap locationInView:self.imageCoverView])) {
        CGPoint point = [tap locationInView:self.imageView];
        UIColor *color = [self.class getPixelColorAtLocation:point inImage:self.imageView.image];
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
    nameField.text = [self.class nameOfColorWithRed:red blue:blue green:green];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Search Color"]) {
        ColorNamePickerViewController *searchViewController = segue.destinationViewController;
        searchViewController.colorOptions=[NSSet setWithArray:[[UIColor searchColors] allKeys]];
        searchViewController.delegate=self;
    }
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    [self performSegueWithIdentifier:@"Search Color" sender:textField];
    
    return NO;
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    NSString *title = [alertView buttonTitleAtIndex:buttonIndex];
    if ([title isEqualToString:@"Try Again"]) {
        self.nameField.text=@"";
    } else if ([title isEqualToString:@"Cancel"]) {
        [self displayColor:self.nameField.backgroundColor];
        self.nameField.frame = CGRectMake(160, 411, 129, 37);
    }
}

+ (BOOL)colorBlind
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"ColorBlind"] boolValue];
}

+ (int)percentExactness
{
    if (![self.class colorBlind]) {
        return 60;
    } else {
        return 50;
    }
}

+ (int)close:(double)number to:(double)othernumber//returns probability 1-100
{
    double subtraction = number-othernumber;
    double positiveSubtraction = subtraction;
    if (subtraction<0) positiveSubtraction*=-1;
    //positiveSubtraction*=CLOSENESS;
    if (positiveSubtraction==0) {
        return 100;
    }
    
    double percent = 100*pow(positiveSubtraction-1, 2);
    if (percent>100) percent=100;
    return percent;
}

+ (NSString *)darkness:(double)number//for primaries
{
    if (number<.3) return @"very dark ";
    else if (number<.5) return @"dark ";
    else if (number<.8) return @"";
    else return @"light ";
}

+ (NSString *)darkOrLight:(double)number//changed specific color, input change from specific
{
    if (number<-.6) return @"very dark ";
    else if (number<-.2) return @"dark ";
    else if (number<.2) return @"";
    else if (number<.6) return @"light ";
    else return @"very light ";
}

+ (NSString *)grayShade:(double)number//changed specific color, input change from specific
{
    if (number<.2) return @"very dark ";
    else if (number<.4) return @"dark ";
    else if (number<.6) return @"";
    else if (number<.8) return @"light ";
    else return @"very light";
}

#define GRAY .1

+ (BOOL)gray:(double)red color:(double)green values:(double)blue
{
    double firstdifference = green-red;
    double seconddifference = blue-red;
    double thirddifference = blue-green;
    if (firstdifference<0) firstdifference*=-1;
    if (seconddifference<0) seconddifference*=-1;
    if (thirddifference<0) thirddifference*=-1;
    return ((thirddifference<GRAY)&&(seconddifference<GRAY)&&(thirddifference<GRAY));
}

+ (NSString *)nameOfColorWithRed:(CGFloat)red blue:(CGFloat)blue green:(CGFloat)green//from 0-1
{
    NSString *name = @"Unknown";
    
    
    if (red<.2){
        if (green<.2) {
            if (blue<.2) {
                return @"black";
            } else {
                return [[self darkness:blue] stringByAppendingString:@"blue"];
            }
        } else {
            if (blue<.2) return [[self darkness:green] stringByAppendingString:@"green"];
        }
    } else {
        if ((green<.2)&&(blue<.2)) return [[self darkness:red] stringByAppendingString:@"red"];
    }
    
    double (^average)(double, double, double)=^(double one, double two, double three) {
        return (one+two+three)/3;
    };
    
    if ((red>.85)&&(green>.85)&&(blue>.85)) return @"white";
    
    if ([self.class gray:red color:green values:blue]) {
        return [[self.class darkOrLight:red] stringByAppendingString:@"gray"];
    }
    
    double compare = [self percentExactness]*3;
    NSDictionary *colors = [NSDictionary dictionaryWithDictionary:[self colors]];
    
    for (NSString *color in colors) {
        NSArray *colorArray = [colors objectForKey:color];
        double redColor = [[colorArray objectAtIndex:0] doubleValue];
        double greenColor = [[colorArray objectAtIndex:1] doubleValue];
        double blueColor = [[colorArray objectAtIndex:2] doubleValue];
        double change = 0;
        while (average(redColor, greenColor, blueColor)>average(red, green, blue)) {
            redColor-=.01;
            greenColor-=.01;
            blueColor-=.01;
            change-=.01;
        }
        while (average(redColor, greenColor, blueColor)<average(red, green, blue)) {
            redColor+=.01;
            greenColor+=.01;
            blueColor+=.01;
            change+=.01;
        }
        int probability = [self close:redColor to:red]+[self close:greenColor to:green]+[self close:blueColor to:blue];
        if ((probability)>compare) {
            compare=probability;
            name=[[self darkOrLight:change] stringByAppendingString:color];
        }
    }
    return name;
}

#pragma mark - View lifecycle

- (void)viewDidLoad
{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(analyzeTap:)];
    [self.imageCoverView addGestureRecognizer:tap];
    [super viewDidLoad];
    UIImage *newImage = [UIImage imageNamed:@"Wheels.png"];
    self.imageView.image=newImage;
    self.imageCoverView.frame=CGRectMake(0, 0, newImage.size.width, newImage.size.height);
    self.imageView.frame=self.imageCoverView.bounds;
    self.scrollView.contentSize=self.imageCoverView.bounds.size;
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

+ (NSDictionary *)colors//highestBrightness
{//red, green, blue
    NSMutableDictionary *colorDictionary = [NSMutableDictionary dictionary];
    void(^addColor)(NSString *,double,double,double) = ^(NSString *colorName, double red, double green, double blue) {
        [colorDictionary setObject:[self colorRed:red green:green blue:blue] forKey:colorName];
    };
    if ([self colorBlind]) {
        addColor(@"yellow",1,1,0);
        addColor(@"cyan",0,1,1);
        addColor(@"magenta",1,0,1);
        addColor(@"purple",127,0,127);
        addColor(@"brown",153,102,51);
        addColor(@"orange",255,127,0);
        addColor(@"orange-red",205,55,0);
        addColor(@"turquoise",0,195,205);
    } else {
        colorDictionary = [NSDictionary dictionaryWithObjectsAndKeys: [self colorRed:1 green:1 blue:0], @"yellow", [self colorRed:0 green:1 blue:1], @"cyan", [self colorRed:1 green:0 blue:1], @"magenta", [self colorRed:127 green:0 blue:127], @"purple", [self colorRed:153 green:102 blue:51], @"brown", [self colorRed:255 green:127 blue:0], @"orange", [self colorRed:205 green:55 blue:0], @"orange-red", [self colorRed:205 green:112 blue:84], @"salmon", [self colorRed:238 green:180 blue:34], @"goldenrod", [self colorRed:102 green:205 blue:170], @"aquamarine", [self colorRed:67 green:205 blue:128], @"sea green", [self colorRed:0 green:195 blue:205], @"turquoise", [self colorRed:159 green:182 blue:205], @"slate gray", [self colorRed:255 green:255 blue:240], @"ivory", [self colorRed:135 green:206 blue:235], @"sky blue", [self colorRed:175 green:255 blue:47], @"green yellow", [self colorRed:154 green:205 blue:50], @"yellow green", [self colorRed:50 green:205 blue:50], @"lime green", [self colorRed:0 green:250 blue:154], @"spring green", [self colorRed:127 green:255 blue:0], @"chartreuse", [self colorRed:34 green:139 blue:34], @"forest green", [self colorRed:240 green:230 blue:140], @"khaki", [self colorRed:255 green:215 blue:0], @"gold", [self colorRed:210 green:180 blue:140], @"tan", [self colorRed:210 green:105 blue:30], @"chocolate", [self colorRed:255 green:99 blue:71], @"tomato", [self colorRed:255 green:127 blue:80], @"coral", [self colorRed:205 green:145 blue:158], @"pink", [self colorRed:148 green:0 blue:211], @"violet", [self colorRed:162 green:205 blue:90], @"olive green", [self colorRed:238 green:121 blue:66], @"sienna", [self colorRed:238 green:44 blue:44], @"firebrick", [self colorRed:180 green:82 blue:205], @"orchid", [self colorRed:205 green:181 blue:205], @"thistle", [self colorRed:245 green:245 blue:220], @"beige", [self colorRed:230 green:230 blue:80], @"lavender", [self colorRed:0 green:128 blue:128], @"teal", [self colorRed:128 green:0 blue:64], @"maroon", [self colorRed:255 green:000 blue:128], @"strawberry", [self colorRed:255 green:204 blue:102], @"cantaloupe", [self colorRed:255 green:255 blue:102], @"banana", [self colorRed:128 green:0 blue:0], @"cayenne", nil];
    }
    
    
    return [colorDictionary copy];
    
}

@synthesize blueLabel, blueSlider, greenLabel, greenSlider, redLabel, redSlider;


- (IBAction)sliderMoved:(UISlider *)sender{
    [self displayColor:[UIColor colorWithRed:self.redSlider.value green:self.greenSlider.value blue:self.blueSlider.value alpha:1]];
}

- (void)switchChanged:(UISwitch *)sender
{
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Changed Color Blind Setting"];
    }
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:![self.class colorBlind]] forKey:@"ColorBlind"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (IBAction)help:(id)sender
{
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Opened Info"];
    }
    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor=[UIColor blackColor];
    
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) vc.title=@"Info";
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:vc];
    navcon.navigationBar.barStyle=UIBarStyleBlackOpaque;
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismissModalViewControllerAnimated:)];
    vc.navigationItem.rightBarButtonItem = backButton;
    UILabel *colorLabel = [[UILabel alloc] initWithFrame:CGRectMake(20,5, 175, 30)];
    colorLabel.text=@"Simple Colors Only:";
    colorLabel.textColor=[UIColor whiteColor];
    colorLabel.backgroundColor=[UIColor clearColor];
    UISwitch *colorSwitch =[[UISwitch alloc] initWithFrame:CGRectMake(180, 5, 40, 30)];
    [colorSwitch setOn:[self.class colorBlind]];
    [colorSwitch addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    CGRect webViewFrame = vc.view.bounds;
    webViewFrame.size.height-=[[navcon navigationBar] bounds].size.height;
    UIWebView *webView = [[UIWebView alloc] initWithFrame:webViewFrame];
    webView.backgroundColor=[UIColor blackColor];
    NSString *path = [[NSBundle mainBundle] pathForResource:@"help.html" ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    [webView loadHTMLString:htmlString baseURL:baseURL];
    [vc.view addSubview:webView];
    [navcon.navigationBar addSubview:colorSwitch];
    [navcon.navigationBar addSubview:colorLabel];
    [self presentModalViewController:navcon animated:YES];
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

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated
{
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
