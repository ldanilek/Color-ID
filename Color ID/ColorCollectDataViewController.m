//
//  ColorCollectDataViewController.m
//  Color ID
//
//  Created by Lee Danilek on 3/16/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "ColorCollectDataViewController.h"
#import <MessageUI/MessageUI.h>

static float randColorValue() {
    return 1.*rand()/RAND_MAX;
}

@interface ColorCollectDataViewController () <MFMailComposeViewControllerDelegate, UITextFieldDelegate>

@property (strong, nonatomic) NSMutableDictionary *colorData;
@property (strong, nonatomic) NSArray *currentColor;//array of 3 NSNumber floats (red, green, blue)
@property (weak, nonatomic) UITextField *dataEntry;

@end

@implementation ColorCollectDataViewController

+ (void)randomize {
    int max = (int)[NSDate timeIntervalSinceReferenceDate]%100;
    for (int i=0; i<max; i++) {
        rand();
    }
}

- (NSMutableArray *)currentColorValuesForName:(NSString *)colorName {
    if (self.colorData[colorName]) {
        return [self.colorData[colorName] mutableCopy];
    }
    return [NSMutableArray array];
}

- (NSArray *)currentColor {
    if (!_currentColor) {
        _currentColor=@[@(randColorValue()), @(randColorValue()), @(randColorValue())];
    }
    return _currentColor;
}

- (void)enterColor:(NSString *)colorName {
    NSMutableArray *currentColorsForName = [self currentColorValuesForName:colorName];
    [currentColorsForName addObject:self.currentColor];
    self.colorData[colorName]=[currentColorsForName copy];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self enterColor:[textField.text lowercaseString]];
    textField.text=nil;
    self.currentColor=nil;
    [self loadColor];
    return NO;
}

- (void)mailComposeController:(MFMailComposeViewController *)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError *)error {
    if (result==MFMailComposeResultSent) {
        [self clearData];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)loadColor {
    self.view.backgroundColor=[UIColor colorWithRed:[self.currentColor[0] floatValue] green:[self.currentColor[1] floatValue] blue:[self.currentColor[2] floatValue] alpha:1];
}

- (void)back {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)viewDidLoad
{
    [self.class randomize];
    [super viewDidLoad];
    
    UIToolbar *toolbar = [[UIToolbar alloc] initWithFrame:CGRectMake(0, 20, self.view.bounds.size.width, 30)];
    [self.view addSubview:toolbar];
    
    UIBarButtonItem *back = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(back)];
    UIBarButtonItem *send = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(emailData)];
    toolbar.items=@[back, [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil], send];

    UITextField *dataEntry = [[UITextField alloc] initWithFrame:CGRectMake(0, 60, 300, 50)];
    dataEntry.autocapitalizationType=UITextAutocapitalizationTypeNone;
    dataEntry.autocorrectionType=UITextAutocorrectionTypeNo;
    dataEntry.delegate=self;
    dataEntry.borderStyle=UITextBorderStyleRoundedRect;
    [self.view addSubview:dataEntry];
    self.dataEntry=dataEntry;
    
    [self loadColor];
}

- (void)viewWillAppear:(BOOL)animated {
    [self.dataEntry becomeFirstResponder];
}

- (void)viewWillDisappear:(BOOL)animated {
    [[NSUserDefaults standardUserDefaults] setObject:self.colorData forKey:@"colorData"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (NSDictionary *)currentData {
    return [self.colorData copy];
}

- (NSMutableDictionary *)colorData {
    if (!_colorData) {
        _colorData = [[[NSUserDefaults standardUserDefaults] objectForKey:@"colorData"] mutableCopy];
        if (!_colorData) {
            _colorData=[NSMutableDictionary dictionary];
        }
    }
    return _colorData;
}

- (void)clearData {
    self.colorData=nil;
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:@"colorData"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)emailData {
    MFMailComposeViewController *compose = [[MFMailComposeViewController alloc] init];
    compose.mailComposeDelegate=self;
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:[self currentData] format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL];
    [compose addAttachmentData:data mimeType:@"text/xml" fileName:@"ColorData"];
    [compose setToRecipients:@[@"shipshapemath@me.com"]];
    [compose setMessageBody:[NSString stringWithFormat:@"Data from %@ is attached", [NSDate date]] isHTML:NO];
    [compose setSubject:@"Color Data"];
    [self presentViewController:compose animated:YES completion:nil];
}

@end
