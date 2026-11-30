//
//  ColorCameraSamplerViewController.m
//  Color ID
//
//  Created by Lee Danilek on 4/3/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

// Most of this code is from the Apple Documentation example AVCam

#import "ColorCameraSamplerViewController.h"
#import <AVFoundation/AVFoundation.h>
#import "ColorCameraPreviewView.h"
#import "UIColor+Naming.h"
#import "ColorImageDownloader.h"
#import "ColorImageView.h"
#import <QuartzCore/QuartzCore.h>

#define AVERAGING_RADIUS (10) // this is the radius of pixels to average around point of interest

// TODO: Get this to work, so can tap to see color at that point. not strictly necessary, because it's easy enough to move camera.
// #define TAPCOLOR

static void * SessionRunningAndDeviceAuthorizedContext = &SessionRunningAndDeviceAuthorizedContext;

@interface ColorCameraSamplerViewController () <AVCaptureVideoDataOutputSampleBufferDelegate, AVCapturePhotoCaptureDelegate>
@property UIEdgeInsets appliedSafeInsets;

// For use in the storyboards.
@property (nonatomic, weak) IBOutlet ColorCameraPreviewView *previewView;
@property (nonatomic, weak) IBOutlet UIButton *cameraButton;
@property (nonatomic, weak) IBOutlet UIButton *stillButton;
@property (nonatomic, weak) IBOutlet UIButton *cancelButton;
@property (nonatomic, weak) IBOutlet UIButton *flashButton;
@property (nonatomic, weak) IBOutlet UILabel *colorNameLabel;
@property (nonatomic, weak) IBOutlet ColorImageView *colorImageView;

@property (nonatomic, weak) IBOutlet UIProgressView *redSlider;
@property (nonatomic, weak) IBOutlet UIProgressView *greenSlider;
@property (nonatomic, weak) IBOutlet UIProgressView *blueSlider;

@property BOOL textColorWasBlack;
#ifdef TAPCOLOR
@property CGPoint locationTapped;
#endif

- (IBAction)cancel:(id)sender;
- (IBAction)changeCamera:(id)sender;
- (IBAction)snapStillImage:(id)sender;
- (IBAction)flashToggle:(id)sender;
- (IBAction)focusAndExposeTap:(UIGestureRecognizer *)gestureRecognizer;

// Session management.
@property (nonatomic) dispatch_queue_t sessionQueue; // Communicate with the session and other session objects on this queue.
@property (nonatomic) AVCaptureSession *session;
@property (nonatomic) AVCaptureDeviceInput *videoDeviceInput;
@property (nonatomic) AVCapturePhotoOutput *stillImageOutput;

// Utilities.
@property (nonatomic, getter = isDeviceAuthorized) BOOL deviceAuthorized;
@property (nonatomic, readonly, getter = isSessionRunningAndDeviceAuthorized) BOOL sessionRunningAndDeviceAuthorized;
@property (nonatomic) id runtimeErrorHandlingObserver;

@property BOOL shouldQuit;
@property (nonatomic) AVCaptureFlashMode flashMode;

@end

@implementation ColorCameraSamplerViewController

#define FLASH_MODE_KEY @"key for stored flash mode"

- (AVCaptureFlashMode)flashMode
{
    NSNumber *flashModeNum;
    int flashMode;
    if ((flashModeNum = [[NSUserDefaults standardUserDefaults] objectForKey:FLASH_MODE_KEY])) {
        flashMode = [flashModeNum intValue];
    }
    else
    {
        self.flashMode = AVCaptureFlashModeAuto;
        flashMode = AVCaptureFlashModeAuto;
    }
    if ([self.class device:[[self videoDeviceInput] device] photoOutput:self.stillImageOutput supportsFlashMode:flashMode]) {
        return flashMode;
    } else
    {
        return AVCaptureFlashModeOff;
    }
}

- (void)showFlashMode
{
    AVCaptureFlashMode flashMode = self.flashMode;
    switch (flashMode) {
        case AVCaptureFlashModeAuto:
            [self.flashButton setImage:[UIImage imageNamed:@"flash_auto"] forState:UIControlStateNormal];
            break;
            
        case AVCaptureFlashModeOff:
            [self.flashButton setImage:[UIImage imageNamed:@"flash_off"] forState:UIControlStateNormal];
            break;
            
        case AVCaptureFlashModeOn:
            [self.flashButton setImage:[UIImage imageNamed:@"flash_on"] forState:UIControlStateNormal];
            break;
            
        default:
            break;
    }
    self.flashButton.enabled = !![[[self videoDeviceInput] device] hasFlash];
}

- (void)setFlashMode:(AVCaptureFlashMode)flashMode
{
    NSNumber *mode = @(flashMode);
    [[NSUserDefaults standardUserDefaults] setObject:mode forKey:FLASH_MODE_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self showFlashMode];
}

- (IBAction)flashToggle:(id)sender
{
    AVCaptureFlashMode next = self.flashMode;
    do {
        switch (next) {
            case AVCaptureFlashModeAuto:
            {
                next = AVCaptureFlashModeOff;
                break;
            }
                
            case AVCaptureFlashModeOn:
            {
                next = AVCaptureFlashModeAuto;
                break;
            }
                
            case AVCaptureFlashModeOff:
            {
                next = AVCaptureFlashModeOn;
                break;
            }
                
            default:
                break;
        }
    } while (![self.class device:[[self videoDeviceInput] device] photoOutput:self.stillImageOutput supportsFlashMode:next]);
    self.flashMode = next;
}

+ (BOOL)device:(AVCaptureDevice *)device photoOutput:(AVCapturePhotoOutput *)photoOutput supportsFlashMode:(AVCaptureFlashMode)flashMode
{
    if (flashMode == AVCaptureFlashModeOff) {
        return YES;
    }
    return [device hasFlash] && [photoOutput.supportedFlashModes containsObject:@(flashMode)];
}

- (IBAction)buttonPressed:(UIView *)sender
{
    sender.alpha = 0.5;
}

- (IBAction)buttonUnpressed:(UIView *)sender
{
    sender.alpha = 1;
}

// from http://www.oomesvisionsystems.com/OVS/Guides/Entries/2012/7/11_Access_camera_pixels_with_AVFoundation.html
- (void)captureOutput:(AVCaptureOutput *)captureOutput
didOutputSampleBuffer:(CMSampleBufferRef)sampleBuffer
       fromConnection:(AVCaptureConnection *)connection
{
    // pixels are in 32BGRA
    CVPixelBufferRef pixelBuffer =
    CMSampleBufferGetImageBuffer(sampleBuffer);
    
    CVPixelBufferLockBaseAddress( pixelBuffer, 0 );
    
    size_t bufferWidth = CVPixelBufferGetWidth(pixelBuffer);
    size_t bufferHeight = CVPixelBufferGetHeight(pixelBuffer);
    size_t rowBytes = CVPixelBufferGetBytesPerRow(pixelBuffer);
    size_t pixelBytes = 4;
    
    unsigned char *base = (unsigned char *)
    CVPixelBufferGetBaseAddress(pixelBuffer);
    
#ifdef TAPCOLOR
    CGPoint location = self.locationTapped;
    CGSize bounds = self.view.bounds.size;
    int centerColumn = bufferWidth * (location.x / bounds.width);
    int centerRow = bufferHeight * (location.y / bounds.height);
#else
    int centerColumn = (int)bufferWidth/2;
    int centerRow = (int)bufferHeight/2;
#endif
    int count = 0;
    CGFloat red = 0;
    CGFloat green = 0;
    CGFloat blue = 0;
    
    for (int row = centerRow-AVERAGING_RADIUS; row <= centerRow+AVERAGING_RADIUS; row++)
    {
        if (row < 0 || row >= (int)bufferHeight) continue;
        for (int col = centerColumn-AVERAGING_RADIUS; col <= centerColumn+AVERAGING_RADIUS; col++)
        {
            if (col < 0 || col >= (int)bufferWidth) continue;
            unsigned char *pixel = base + (row * rowBytes) + (col * pixelBytes);
            red += ((CGFloat)pixel[2])/255.0;
            green += ((CGFloat)pixel[1])/255.0;
            blue += ((CGFloat)pixel[0])/255.0;
            count++;
        }
    }
    CVPixelBufferUnlockBaseAddress( pixelBuffer, 0 );
    if (count == 0) return;
    red /= count;
    green /= count;
    blue /= count;
    
    dispatch_async(dispatch_get_main_queue(), ^{
        UIColor *color = [UIColor colorWithRed:red green:green blue:blue alpha:1];
        self.colorImageView.colorAtPoint = color;
        self.colorNameLabel.text = color.name;
        BOOL textColorBlack = green > 0.5 || red > 0.5 || blue > 0.5;
        /*if (red < 0 || green < 0 || blue < 0 || red > 1 || green > 1 || blue > 1) {
            NSLog(@"WTF?");
        }*/
        [self.redSlider setProgress:red animated:NO];
        [self.greenSlider setProgress:green animated:NO];
        [self.blueSlider setProgress:blue animated:NO];
        if (textColorBlack && !self.textColorWasBlack) self.colorNameLabel.textColor = [UIColor blackColor];
        else if (!textColorBlack && self.textColorWasBlack) self.colorNameLabel.textColor = [UIColor whiteColor];
        self.textColorWasBlack = textColorBlack;
        self.colorNameLabel.backgroundColor = color;
    });

}

- (IBAction)cancel:(id)sender
{
    [self.delegate cameraSamplerCanceled];
}

- (BOOL)isSessionRunningAndDeviceAuthorized
{
    return [[self session] isRunning] && [self isDeviceAuthorized];
}

+ (NSSet *)keyPathsForValuesAffectingSessionRunningAndDeviceAuthorized
{
    return [NSSet setWithObjects:@"session.running", @"deviceAuthorized", nil];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    [self showNoCameraAlertIfNeeded];
}

- (void)showNoCameraAlertIfNeeded
{
    if (!self.shouldQuit || !self.viewIfLoaded.window || self.presentedViewController) return;
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:@"No Camera" message:@"To use this feature, your device must have video capabilities" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Ok" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        [self.delegate cameraSamplerCanceled];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (AVCaptureVideoOrientation)currentVideoOrientation
{
    UIWindowScene *scene = self.view.window.windowScene;
    if (!scene) {
        for (UIScene *connected in [UIApplication sharedApplication].connectedScenes) {
            if ([connected isKindOfClass:[UIWindowScene class]]) {
                scene = (UIWindowScene *)connected;
                break;
            }
        }
    }
    UIInterfaceOrientation orientation = scene ? scene.interfaceOrientation : UIInterfaceOrientationUnknown;
    if (orientation == UIInterfaceOrientationUnknown) orientation = UIInterfaceOrientationPortrait;
    return (AVCaptureVideoOrientation)orientation;
}

- (void)viewWillDisappear:(BOOL)animated
{
    [[UIApplication sharedApplication] setIdleTimerDisabled:NO];
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad
{
    self.view.backgroundColor = [UIColor whiteColor];
    self.colorNameLabel.text = nil;
    self.colorNameLabel.backgroundColor = [UIColor whiteColor];
    [super viewDidLoad];
    self.previewView.frame = self.view.bounds;
    
    self.cancelButton.accessibilityLabel = @"Back button";
    self.stillButton.accessibilityLabel = @"Shutter button";
    self.stillButton.accessibilityHint = @"Double tap to take picture";
    self.cameraButton.accessibilityLabel = @"Camera toggle button";
    self.cameraButton.accessibilityHint = @"Double tap to toggle between front and rear cameras";
    
    self.textColorWasBlack = YES;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(focusAndExposeTap:)];
    [self.previewView addGestureRecognizer:tap];
    
    // Create the AVCaptureSession
    AVCaptureSession *session = [[AVCaptureSession alloc] init];
    [self setSession:session];
    
    // Setup the preview view
    [[self previewView] setSession:session];
    
    // Check for device authorization
    [self checkDeviceAuthorizationStatus];
    
    // In general it is not safe to mutate an AVCaptureSession or any of its inputs, outputs, or connections from multiple threads at the same time.
    // Why not do all of this on the main queue?
    // -[AVCaptureSession startRunning] is a blocking call which can take a long time. We dispatch session setup to the sessionQueue so that the main queue isn't blocked (which keeps the UI responsive).
    
    dispatch_queue_t sessionQueue = dispatch_queue_create("session queue", DISPATCH_QUEUE_SERIAL);
    [self setSessionQueue:sessionQueue];
    
    dispatch_async(sessionQueue, ^{
        NSError *error = nil;
        
        AVCaptureDevice *videoDevice = [ColorCameraSamplerViewController deviceWithMediaType:AVMediaTypeVideo preferringPosition:AVCaptureDevicePositionBack];
        AVCaptureDeviceInput *videoDeviceInput = videoDevice ? [AVCaptureDeviceInput deviceInputWithDevice:videoDevice error:&error] : nil;
        
        if (!videoDeviceInput)
        {
            NSLog(@"No video input: %@", error);
            self.shouldQuit = YES;
            dispatch_async(dispatch_get_main_queue(), ^{
                [self showNoCameraAlertIfNeeded];
            });
            return;
        }
        
        if ([session canAddInput:videoDeviceInput])
        {
            [session addInput:videoDeviceInput];
            [self setVideoDeviceInput:videoDeviceInput];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                // Why are we dispatching this to the main queue?
                // Because AVCaptureVideoPreviewLayer is the backing layer for AVCamPreviewView and UIView can only be manipulated on main thread.
                // Note: As an exception to the above rule, it is not necessary to serialize video orientation changes on the AVCaptureVideoPreviewLayer’s connection with other session manipulation.
                
                [[(AVCaptureVideoPreviewLayer *)[[self previewView] layer] connection] setVideoOrientation:[self currentVideoOrientation]];
                [self showFlashMode]; // disable button if needed
            });
        }
        
        AVCapturePhotoOutput *stillImageOutput = [[AVCapturePhotoOutput alloc] init];
        if ([session canAddOutput:stillImageOutput])
        {
            [session addOutput:stillImageOutput];
            [self setStillImageOutput:stillImageOutput];
        }
        
        //from http://www.oomesvisionsystems.com/OVS/Guides/Entries/2012/7/11_Access_camera_pixels_with_AVFoundation.html
        AVCaptureVideoDataOutput *output = [[AVCaptureVideoDataOutput alloc] init];
        if ([session canAddOutput:output]) {
            [output setAlwaysDiscardsLateVideoFrames:YES];
            [output setVideoSettings:[NSDictionary dictionaryWithObject:[NSNumber numberWithInt:kCVPixelFormatType_32BGRA] forKey:(id)kCVPixelBufferPixelFormatTypeKey]];
            [output setSampleBufferDelegate:self queue:self.sessionQueue];
            [session addOutput:output];
        }
        
    });
}

- (void)viewWillAppear:(BOOL)animated
{
    dispatch_async([self sessionQueue], ^{
        [self addObserver:self forKeyPath:@"sessionRunningAndDeviceAuthorized" options:(NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew) context:SessionRunningAndDeviceAuthorizedContext];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(subjectAreaDidChange:) name:AVCaptureDeviceSubjectAreaDidChangeNotification object:[[self videoDeviceInput] device]];
        
        __weak ColorCameraSamplerViewController *weakSelf = self;
        [self setRuntimeErrorHandlingObserver:[[NSNotificationCenter defaultCenter] addObserverForName:AVCaptureSessionRuntimeErrorNotification object:[self session] queue:nil usingBlock:^(NSNotification *note) {
            ColorCameraSamplerViewController *strongSelf = weakSelf;
            dispatch_async([strongSelf sessionQueue], ^{
                // Manually restarting the session since it must have been stopped due to an error.
                [[strongSelf session] startRunning];
            });
        }]];
        [[self session] startRunning];
    });
    self.colorImageView.frame = self.view.bounds;
    self.colorImageView.drawCrosshairs = YES;
    self.colorImageView.locationOfInterest = CGPointMake(self.colorImageView.bounds.size.width/2, self.colorImageView.bounds.size.height/2);
#ifdef TAPCOLOR
    self.locationTapped = self.colorImageView.locationOfInterest;
#endif
    self.colorNameLabel.layer.borderColor = [UIColor grayColor].CGColor;
    self.colorNameLabel.layer.borderWidth = 2;
    self.colorNameLabel.font = [UIFont fontWithName:@"Futura-Medium" size:26];
    [super viewWillAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    dispatch_async([self sessionQueue], ^{
        [[self session] stopRunning];
        
        [[NSNotificationCenter defaultCenter] removeObserver:self name:AVCaptureDeviceSubjectAreaDidChangeNotification object:[[self videoDeviceInput] device]];
        [[NSNotificationCenter defaultCenter] removeObserver:[self runtimeErrorHandlingObserver]];
        
        [self removeObserver:self forKeyPath:@"sessionRunningAndDeviceAuthorized" context:SessionRunningAndDeviceAuthorizedContext];
    });
    [super viewDidDisappear:animated];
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
    CGFloat top = MAX(0, safe.top - 0);
    CGFloat bottom = safe.bottom;
    CGFloat dTop = top - self.appliedSafeInsets.top;
    CGFloat dBottom = bottom - self.appliedSafeInsets.bottom;
    if (dTop == 0 && dBottom == 0) return;
    self.appliedSafeInsets = UIEdgeInsetsMake(top, 0, bottom, 0);
    UIView *header = self.colorNameLabel.superview;
    UIView *toolbar = self.flashButton.superview;
    header.frame = CGRectOffset(header.frame, 0, dTop);
    toolbar.frame = CGRectOffset(toolbar.frame, 0, -dBottom);
}

- (BOOL)prefersStatusBarHidden
{
    return YES;
}

- (BOOL)shouldAutorotate
{
    return NO;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskAll;
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [coordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
        [[(AVCaptureVideoPreviewLayer *)[[self previewView] layer] connection] setVideoOrientation:[self currentVideoOrientation]];
    }];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    if (context == SessionRunningAndDeviceAuthorizedContext)
    {
        BOOL isRunning = [change[NSKeyValueChangeNewKey] boolValue];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            self.cameraButton.enabled = isRunning;
            self.stillButton.enabled = isRunning;
        });
    }
    else
    {
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
}

#pragma mark Actions

- (IBAction)changeCamera:(id)sender
{
    [[self cameraButton] setEnabled:NO];
    [[self stillButton] setEnabled:NO];
    
    dispatch_async([self sessionQueue], ^{
        AVCaptureDevice *currentVideoDevice = [[self videoDeviceInput] device];
        AVCaptureDevicePosition preferredPosition = AVCaptureDevicePositionUnspecified;
        AVCaptureDevicePosition currentPosition = [currentVideoDevice position];
        
        switch (currentPosition)
        {
            case AVCaptureDevicePositionUnspecified:
                preferredPosition = AVCaptureDevicePositionBack;
                break;
            case AVCaptureDevicePositionBack:
                preferredPosition = AVCaptureDevicePositionFront;
                break;
            case AVCaptureDevicePositionFront:
                preferredPosition = AVCaptureDevicePositionBack;
                break;
        }
        
        AVCaptureDevice *videoDevice = [ColorCameraSamplerViewController deviceWithMediaType:AVMediaTypeVideo preferringPosition:preferredPosition];
        AVCaptureDeviceInput *videoDeviceInput = videoDevice ? [AVCaptureDeviceInput deviceInputWithDevice:videoDevice error:nil] : nil;
        if (!videoDeviceInput || ![self videoDeviceInput])
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                [[self cameraButton] setEnabled:YES];
                [[self stillButton] setEnabled:YES];
            });
            return;
        }
        
        [[self session] beginConfiguration];
        
        [[self session] removeInput:[self videoDeviceInput]];
        if ([[self session] canAddInput:videoDeviceInput])
        {
            [[NSNotificationCenter defaultCenter] removeObserver:self name:AVCaptureDeviceSubjectAreaDidChangeNotification object:currentVideoDevice];

            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(subjectAreaDidChange:) name:AVCaptureDeviceSubjectAreaDidChangeNotification object:videoDevice];
            
            [[self session] addInput:videoDeviceInput];
            [self setVideoDeviceInput:videoDeviceInput];
        }
        else
        {
            [[self session] addInput:[self videoDeviceInput]];
            preferredPosition = currentPosition;
        }
        
        [[self session] commitConfiguration];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.cameraButton setImage:[UIImage imageNamed:preferredPosition == AVCaptureDevicePositionBack ? @"camera_rear" : @"camera_front"] forState:UIControlStateNormal];
            [[self cameraButton] setEnabled:YES];
            [[self stillButton] setEnabled:YES];
            [self showFlashMode];
        });
    });
}

- (IBAction)snapStillImage:(id)sender
{
    dispatch_async([self sessionQueue], ^{
        // Update the orientation on the still image output video connection before capturing.
        [[[self stillImageOutput] connectionWithMediaType:AVMediaTypeVideo] setVideoOrientation:[[(AVCaptureVideoPreviewLayer *)[[self previewView] layer] connection] videoOrientation]];
        
        AVCapturePhotoOutput *photoOutput = [self stillImageOutput];
        if (!photoOutput) return;
        AVCapturePhotoSettings *settings = [AVCapturePhotoSettings photoSettings];
        AVCaptureFlashMode flashMode = self.flashMode;
        if ([photoOutput.supportedFlashModes containsObject:@(flashMode)]) {
            settings.flashMode = flashMode;
        }
        [photoOutput capturePhotoWithSettings:settings delegate:self];
    });
}

- (void)captureOutput:(AVCapturePhotoOutput *)output didFinishProcessingPhoto:(nonnull AVCapturePhoto *)photo error:(nullable NSError *)error {
    if (error != nil) {
        NSLog(@"error in capturing photo output: %@", error.localizedDescription);
        return;
    }
    NSData *data = [photo fileDataRepresentation];
    UIImage *image = data ? [UIImage imageWithData:data] : nil;
    if (image) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.delegate cameraSamplerTookPhoto:image];
        });
    }
}

- (void)captureOutput:(AVCapturePhotoOutput *)output willCapturePhotoForResolvedSettings:(AVCaptureResolvedPhotoSettings *)resolvedSettings
{
    [self runStillImageCaptureAnimation];
}

- (IBAction)focusAndExposeTap:(UIGestureRecognizer *)gestureRecognizer
{
    CGPoint location = [gestureRecognizer locationInView:[gestureRecognizer view]];
    CGPoint devicePoint = [(AVCaptureVideoPreviewLayer *)[[self previewView] layer] captureDevicePointOfInterestForPoint:location];
#ifdef TAPCOLOR
    self.locationTapped = location;
    self.colorImageView.locationOfInterest = location;
#endif
    [self focusWithMode:AVCaptureFocusModeAutoFocus exposeWithMode:AVCaptureExposureModeAutoExpose atDevicePoint:devicePoint monitorSubjectAreaChange:YES];
}

- (void)subjectAreaDidChange:(NSNotification *)notification
{
    CGPoint devicePoint = CGPointMake(.5, .5);
    [self focusWithMode:AVCaptureFocusModeContinuousAutoFocus exposeWithMode:AVCaptureExposureModeContinuousAutoExposure atDevicePoint:devicePoint monitorSubjectAreaChange:NO];
}

#pragma mark Device Configuration

- (void)focusWithMode:(AVCaptureFocusMode)focusMode exposeWithMode:(AVCaptureExposureMode)exposureMode atDevicePoint:(CGPoint)point monitorSubjectAreaChange:(BOOL)monitorSubjectAreaChange
{
    dispatch_async([self sessionQueue], ^{
        AVCaptureDevice *device = [[self videoDeviceInput] device];
        NSError *error = nil;
        if ([device lockForConfiguration:&error])
        {
            if ([device isFocusPointOfInterestSupported] && [device isFocusModeSupported:focusMode])
            {
                [device setFocusMode:focusMode];
                [device setFocusPointOfInterest:point];
            }
            if ([device isExposurePointOfInterestSupported] && [device isExposureModeSupported:exposureMode])
            {
                [device setExposureMode:exposureMode];
                [device setExposurePointOfInterest:point];
            }
            [device setSubjectAreaChangeMonitoringEnabled:monitorSubjectAreaChange];
            [device unlockForConfiguration];
        }
        else
        {
            NSLog(@"%@", error);
        }
    });
}

+ (AVCaptureDevice *)deviceWithMediaType:(NSString *)mediaType preferringPosition:(AVCaptureDevicePosition)position
{
    AVCaptureDeviceDiscoverySession *discovery = [AVCaptureDeviceDiscoverySession discoverySessionWithDeviceTypes:@[AVCaptureDeviceTypeBuiltInWideAngleCamera] mediaType:mediaType position:AVCaptureDevicePositionUnspecified];
    NSArray *devices = discovery.devices;
    AVCaptureDevice *captureDevice = [devices firstObject];
    
    for (AVCaptureDevice *device in devices)
    {
        if ([device position] == position)
        {
            captureDevice = device;
            break;
        }
    }
    
    return captureDevice;
}

#pragma mark UI

- (void)runStillImageCaptureAnimation
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [[[self previewView] layer] setOpacity:0.0];
        [UIView animateWithDuration:.25 animations:^{
            [[[self previewView] layer] setOpacity:1.0];
        }];
        UIActivityIndicatorView *activity = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
        activity.center = self.stillButton.center;
        dispatch_async(self.sessionQueue, ^{
            [self.previewView freeze];
        });
        [self.stillButton.superview addSubview:activity];
        [activity startAnimating];
        [UIView animateWithDuration:0.25 animations:^{
            self.stillButton.transform = CGAffineTransformMakeScale(0.01, 0.01);
        }];
    });
}

- (void)checkDeviceAuthorizationStatus
{
    NSString *mediaType = AVMediaTypeVideo;
    
    [AVCaptureDevice requestAccessForMediaType:mediaType completionHandler:^(BOOL granted) {
        if (granted)
        {
            //Granted access to mediaType
            [self setDeviceAuthorized:YES];
        }
        else
        {
            //Not granted access to mediaType
            dispatch_async(dispatch_get_main_queue(), ^{
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Camera Error"
                                                                               message:@"Color ID doesn't have permission to use Camera, please change privacy settings"
                                                                        preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"Settings" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
                    [self.delegate cameraSamplerCanceled];
                }]];
                [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                    [self.delegate cameraSamplerCanceled];
                }]];
                [self presentViewController:alert animated:YES completion:nil];
                [self setDeviceAuthorized:NO];
            });
        }
    }];
}

- (void)dealloc {
    AVCaptureInput* input = self.session.inputs.lastObject;
    if (input) [self.session removeInput:input];
    AVCaptureVideoDataOutput* output = self.session.outputs.lastObject;
    if (output) [self.session removeOutput:output];
    if (self.session.isRunning) [self.session stopRunning];
}

@end
