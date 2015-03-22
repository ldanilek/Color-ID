//
//  ColorSamplerTableViewController.m
//  Color ID
//
//  Created by Lee Danilek on 3/21/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import "ColorSamplerTableViewController.h"
#import "ColorImageDownloader.h"

@interface ColorSamplerTableViewController ()

@property (strong) NSArray *photoData;
@property (strong) NSMutableArray *detailObjects;

@end

@implementation ColorSamplerTableViewController

- (void)cancel
{
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"Choose Sample Image";
    
    UIBarButtonItem *cancel = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancel)];
    self.navigationItem.rightBarButtonItem = cancel;
    self.navigationController.toolbarHidden = NO;
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 11, self.view.bounds.size.width, 21)];
    label.text = @"* right side is colorblind";
    label.font = [UIFont fontWithName:@"Helvetica-Bold" size:18];
    label.backgroundColor = [UIColor clearColor];
    label.textColor = [UIColor colorWithRed:157.0/255.0 green:157.0/255.0 blue:157.0/255.0 alpha:1.0];
    label.textAlignment = NSTextAlignmentCenter;
    UIBarButtonItem *labelButton = [[UIBarButtonItem alloc] initWithCustomView:label];
    self.toolbarItems = @[labelButton];
    
    self.photoData = [self samplePhotoData];
    
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.photoData.count;
}

#define CELL_IMAGE_TAG -1
#define CELL_PROGRESS_TAG -2
#define IMAGE_HEIGHT 38
#define IMAGE_WIDTH 90
#define IMAGE_PADDING 3

// do not put in getter because want to be threadsafe
- (NSMutableArray *)loadedDetailObjects
{
    if (!self.detailObjects) {
        self.detailObjects = [NSMutableArray array];
        int indexWithBumData = -1;
        int index = 0;
        for (NSArray *photoData in self.photoData) {
            switch ([photoData[2] intValue]) {
                case StorageInternet:
                    [self.detailObjects addObject:@"Download"];
                    break;
                    
                case StorageLocal:
                {
                    NSString *path = [(NSString *)NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:photoData[1]];
                    UIImage *downloaded = [UIImage imageWithContentsOfFile:path];
                    if (downloaded) {
                        [self.detailObjects addObject:downloaded];
                    } else {
                        indexWithBumData = index;
                    }
                }
                    break;
                    
                case StorageProject:
                    [self.detailObjects addObject:[UIImage imageNamed:photoData[1]]];
                    break;
                    
                default:
                    break;
            }
            index++;
            if (indexWithBumData >= 0) {
                break;
            }
        }
        if (indexWithBumData >= 0) {
            // mustRedownloadPhotoAtIndex:indexWithBumData];
            NSMutableArray *mutablePhotosData = [NSMutableArray arrayWithArray:self.photoData];
            [mutablePhotosData removeObjectAtIndex:indexWithBumData];
            self.photoData = [mutablePhotosData copy];
            [[NSUserDefaults standardUserDefaults] setObject:self.photoData forKey:SAMPLE_PHOTO_KEY];
            [[NSUserDefaults standardUserDefaults] synchronize];
            self.photoData = [self samplePhotoData];
            self.detailObjects = nil;
            return [self loadedDetailObjects];
        }
    }
    return self.detailObjects;
}

- (NSArray *)samplePhotoData {
    
    NSMutableArray *basePhotoData;
    basePhotoData = [@[
                       @[@"Color Wheel", @"ColorIcon.png", @(StorageProject)],
                       //@[@"Logo", @"Logo.png", @(StorageProject)],
                       @[@"Puppies", @"http://leedanilek.com/colorphotos/puppies.JPG", @(StorageInternet)],
                       @[@"Rainbow", @"http://leedanilek.com/colorphotos/rainbow.JPG", @(StorageInternet)],
                       @[@"Rubik's Cube*", @"http://leedanilek.com/colorphotos/blind_rubik.png", @(StorageInternet)],
                       @[@"Ship", @"http://leedanilek.com/colorphotos/ship.JPG", @(StorageInternet)],
                       @[@"Color Wheel*", @"http://leedanilek.com/colorphotos/blind_wheel.png", @(StorageInternet)],
                       @[@"Mountainside", @"http://leedanilek.com/colorphotos/mountainside.JPG", @(StorageInternet)],
                       @[@"Bee", @"http://leedanilek.com/colorphotos/bee.JPG", @(StorageInternet)],
                       @[@"Sunset", @"http://leedanilek.com/colorphotos/sunset.JPG", @(StorageInternet)],
                       @[@"Big Color Wheel", @"http://leedanilek.com/colorphotos/bigwheel.png", @(StorageInternet)],
                       @[@"Hummingbird", @"http://leedanilek.com/colorphotos/hummingbird.JPG", @(StorageInternet)],
                       @[@"Crayons*", @"http://leedanilek.com/colorphotos/blind_crayons.png", @(StorageInternet)],
                       ] mutableCopy];
    NSMutableArray *photoData;
    if ((photoData = [[[NSUserDefaults standardUserDefaults] objectForKey:SAMPLE_PHOTO_KEY] mutableCopy])) {
        for (NSArray *photo in basePhotoData) {
            // search for name in photoData. if name doesn't already exist, add it
            BOOL found = NO;
            for (NSArray *havePhoto in photoData) {
                found = found || [photo[0] isEqualToString:havePhoto[0]];
            }
            if (!found) {
                [photoData addObject:photo];
            }
        }
        for (int i = (int)photoData.count - 1; i >= 0; i--) {
            // search for name in basePhotoData. if name doesn't exist, remove it
            BOOL found = NO;
            for (NSArray *shouldHavePhoto in basePhotoData)
            {
                found = found || [photoData[i][0] isEqualToString:shouldHavePhoto[0]];
            }
            if (!found) {
                [photoData removeObjectAtIndex:i];
            }
        }
    } else {
        // first value is name, second is file path, third is where file is stored.
        photoData = basePhotoData;
    }
    [[NSUserDefaults standardUserDefaults] setObject:[photoData copy] forKey:SAMPLE_PHOTO_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return [photoData copy];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SamplePhotoCell" forIndexPath:indexPath];
    
    // Configure the cell...
    cell.textLabel.text = self.photoData[indexPath.row][0];
    
    UIImageView *imageView;
    if (!(imageView = (UIImageView *)[cell.contentView viewWithTag:CELL_IMAGE_TAG])) {
        imageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - IMAGE_PADDING - IMAGE_WIDTH, IMAGE_PADDING, IMAGE_WIDTH, IMAGE_HEIGHT)];
        imageView.tag = CELL_IMAGE_TAG;
        imageView.contentMode = UIViewContentModeScaleAspectFit;
        [cell.contentView addSubview:imageView];
    }
    UIProgressView *progressView;
    if (!(progressView = (UIProgressView *)[cell.contentView viewWithTag:CELL_PROGRESS_TAG])) {
        progressView = [[UIProgressView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 2)];
        progressView.tag = CELL_PROGRESS_TAG;
        [cell.contentView addSubview:progressView];
    }
    progressView.alpha = 0;
    
    id detailObject = [self loadedDetailObjects][indexPath.row];
    imageView.image = [detailObject isKindOfClass:[UIImage class]] ? detailObject : nil;
    cell.detailTextLabel.text = [detailObject isKindOfClass:[NSString class]] ? detailObject : nil;
    
    return cell;
}

// sets text or image to be on screen in the right place (even including tableview dequeueing)
- (void)setDetailObject:(id)detailObject forIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
    UIImageView *imageView = (UIImageView *)[cell.contentView viewWithTag:CELL_IMAGE_TAG];
    imageView.image = [detailObject isKindOfClass:[UIImage class]] ? detailObject : nil;
    cell.detailTextLabel.text = [detailObject isKindOfClass:[NSString class]] ? detailObject : nil;
    [self loadedDetailObjects][indexPath.row] = detailObject;
}

// puts image on screen, stores it in memory, and updates photoData (locally and in NSUserDefaults)
- (void)storeImage:(UIImage *)image named:(NSString *)name forIndexPath:(NSIndexPath *)indexPath
{
    [self setDetailObject:image forIndexPath:indexPath];
    
    [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
        NSString *newFileName = [name stringByAppendingString:@".png"];
        
        // from http://stackoverflow.com/questions/14531912/storing-images-locally-on-an-ios-device
        NSData *imageData = UIImagePNGRepresentation(image);
        
        NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
        NSString *documentsDirectory = paths.lastObject;
        
        NSString *path = newFileName; // this will be stored, for later access. must be appended to documents path
        
        NSString *imagePath = [documentsDirectory stringByAppendingPathComponent:path];
        
        if (!imagePath || ![imageData writeToFile:imagePath atomically:YES])
        {
            NSLog(@"Could not store image in documents directory at %@", imagePath);
            return;
        }
        
        NSLog(@"Saved image to path:%@", imagePath);
        
        NSMutableArray *mutablePhotosData = [NSMutableArray arrayWithArray:self.photoData];
        NSMutableArray *mutablePhotoData = [NSMutableArray arrayWithArray:self.photoData[indexPath.row]];
        mutablePhotoData[1] = path;
        mutablePhotoData[2] = @(StorageLocal);
        mutablePhotosData[indexPath.row] = [mutablePhotoData copy];
        self.photoData = [mutablePhotosData copy];
        [[NSUserDefaults standardUserDefaults] setObject:self.photoData forKey:SAMPLE_PHOTO_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }];
}

- (void)setProgress:(float)progress forIndexPath:(NSIndexPath *)indexPath
{
    UIProgressView *progressView = (UIProgressView *)[[self.tableView cellForRowAtIndexPath:indexPath].contentView viewWithTag:CELL_PROGRESS_TAG];
    progressView.progress = progress;
    progressView.alpha = progress < 0.999;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([[self loadedDetailObjects][indexPath.row] isEqual:@"Download"]) {
        // download image
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        [self setDetailObject:@"Downloading..." forIndexPath:indexPath];
        NSURL *url = [NSURL URLWithString:self.photoData[indexPath.row][1]];
        NSString *name = [[url lastPathComponent] substringToIndex:[[url lastPathComponent] rangeOfString:@"."].location];
        __block NSUInteger totalBytes = 100000;
        __block NSUInteger loadedBytes = 0;
        [ColorImageDownloader downloadImageForURL:url completionBlock:^(UIImage *image, NSUInteger bytes) {
            [self setDetailObject:@"100%" forIndexPath:indexPath];
            [self setProgress:1 forIndexPath:indexPath];
            [self storeImage:image named:name forIndexPath:indexPath];
        } progressBlocks:^(NSUInteger bytesLoaded) {
            loadedBytes += bytesLoaded;
            int percent = (int)(100*loadedBytes/totalBytes);
            NSLog(@"%d", percent);
            [self setProgress:((float)loadedBytes)/totalBytes forIndexPath:indexPath];
            [self setDetailObject:[NSString stringWithFormat:@"%d%%", percent] forIndexPath:indexPath];
        } :^(NSUInteger bytesTotal) {
            if (bytesTotal > 0) totalBytes = bytesTotal;
            int percent = (int)(100*loadedBytes/totalBytes);
            NSLog(@"%d", percent);
            [self setProgress:((float)loadedBytes)/totalBytes forIndexPath:indexPath];
            [self setDetailObject:[NSString stringWithFormat:@"%d%%", percent] forIndexPath:indexPath];
        }];
    } else if ([[self loadedDetailObjects][indexPath.row] isKindOfClass:[UIImage class]]) {
        // return image
        UIImageView *imageView = (UIImageView *)[[tableView cellForRowAtIndexPath:indexPath].contentView viewWithTag:CELL_IMAGE_TAG];
        [self.delegate colorSampler:self choseImage:imageView.image];
    }
}

- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object = [self loadedDetailObjects][indexPath.row];
    return [object isEqual:@"Download"] || [object isKindOfClass:[UIImage class]];
}

@end
