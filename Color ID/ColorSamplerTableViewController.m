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

@end

@implementation ColorSamplerTableViewController

#define MUST_DOWNLOAD_TEXT @"Download"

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
- (NSArray *)loadedDetailObjects
{
    if (!self.delegate.detailObjects) {
        NSMutableArray *detailObjects = [NSMutableArray array];
        int indexWithBumData = -1;
        int index = 0;
        for (NSArray *photoData in self.photoData) {
            switch ([photoData[2] intValue]) {
                case StorageInternet:
                    [detailObjects addObject:MUST_DOWNLOAD_TEXT];
                    break;
                    
                case StorageLocal:
                {
                    UIImage *downloaded = [ColorImageDownloader getImageNamed:photoData[1]];
                    if (downloaded) {
                        [detailObjects addObject:downloaded];
                    } else {
                        indexWithBumData = index;
                    }
                }
                    break;
                    
                case StorageProject:
                    [detailObjects addObject:[UIImage imageNamed:photoData[1]]];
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
            return [self loadedDetailObjects];
        }
        [self.delegate setDetailObjects:[detailObjects copy]];
    }
    return self.delegate.detailObjects;
}

- (NSArray *)samplePhotoData {
    
    NSMutableArray *basePhotoData;
    basePhotoData = [@[
                       @[@"Color Wheel", @"ColorIcon.png", @(StorageProject)],
                       @[@"Puppies", @"http://leedanilek.com/colorphotos/puppies.JPG", @(StorageInternet)],
                       @[@"Markers*", @"http://leedanilek.com/colorphotos/blind_marker.png", @(StorageInternet)],
                       @[@"Snow Angel", @"http://leedanilek.com/colorphotos/snow_angel.JPG", @(StorageInternet)],
                       @[@"Rainbow", @"http://leedanilek.com/colorphotos/rainbow.JPG", @(StorageInternet)],
                       @[@"Rubik's Cube*", @"http://leedanilek.com/colorphotos/blind_rubik.png", @(StorageInternet)],
                       @[@"Treehouse", @"http://leedanilek.com/colorphotos/treehouse.jpg", @(StorageInternet)],
                       @[@"Juggling Balls", @"http://leedanilek.com/colorphotos/juggling_balls.JPG", @(StorageInternet)],
                       @[@"Ship", @"http://leedanilek.com/colorphotos/ship.JPG", @(StorageInternet)],
                       @[@"Color Wheel*", @"http://leedanilek.com/colorphotos/blind_wheel.png", @(StorageInternet)],
                       @[@"Mountainside", @"http://leedanilek.com/colorphotos/mountainside.JPG", @(StorageInternet)],
                       @[@"Bee", @"http://leedanilek.com/colorphotos/bee.JPG", @(StorageInternet)],
                       @[@"Sunset", @"http://leedanilek.com/colorphotos/sunset.JPG", @(StorageInternet)],
                       @[@"Big Color Wheel", @"http://leedanilek.com/colorphotos/bigwheel.png", @(StorageInternet)],
                       @[@"Hummingbird", @"http://leedanilek.com/colorphotos/hummingbird.JPG", @(StorageInternet)],
                       @[@"Crayons*", @"http://leedanilek.com/colorphotos/blind_crayons.png", @(StorageInternet)],
                       @[@"Dinghy", @"http://leedanilek.com/colorphotos/duckling.JPG", @(StorageInternet)],
                       @[@"Puppy", @"http://leedanilek.com/colorphotos/puppy.JPG", @(StorageInternet)],
                       @[@"Large Rainbow", @"http://leedanilek.com/colorphotos/full_rainbow.JPG", @(StorageInternet)],
                       @[@"Stained Glass", @"http://leedanilek.com/colorphotos/stained_glass.JPG", @(StorageInternet)],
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
    
    id detailObject = [self loadedDetailObjects][indexPath.row];
    if ([detailObject isKindOfClass:[NSNumber class]]) {
        progressView.progress = [detailObject doubleValue];
        progressView.alpha = progressView.progress < 0.999;
    } else {
        progressView.alpha = 0;
    }
    
    imageView.image = [detailObject isKindOfClass:[UIImage class]] ? detailObject : nil;
    cell.detailTextLabel.text = [detailObject isKindOfClass:[NSString class]] ? detailObject : @" ";
    cell.detailTextLabel.text = [detailObject isKindOfClass:[NSNumber class]] ? [NSString stringWithFormat:@"%d%%", (int)([detailObject doubleValue]*100)] : cell.detailTextLabel.text;
    
    return cell;
}

// sets text or image to be on screen in the right place (even including tableview dequeueing)
- (void)setDetailObject:(id)detailObject forIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
    UIImageView *imageView = (UIImageView *)[cell.contentView viewWithTag:CELL_IMAGE_TAG];
    imageView.image = [detailObject isKindOfClass:[UIImage class]] ? detailObject : nil;
    cell.detailTextLabel.text = [detailObject isKindOfClass:[NSString class]] ? detailObject : @" ";
    cell.detailTextLabel.text = [detailObject isKindOfClass:[NSNumber class]] ? [NSString stringWithFormat:@"%d%%", (int)([detailObject doubleValue]*100)] : cell.detailTextLabel.text;
    if ([detailObject isKindOfClass:[NSNumber class]]) {
        [self setProgress:[detailObject floatValue] forIndexPath:indexPath];
    }
}

// puts image on screen, stores it in memory, and updates photoData (locally and in NSUserDefaults)
- (void)storeImage:(UIImage *)image named:(NSString *)name forIndexPath:(NSIndexPath *)indexPath
{
    [self.delegate setDetailObject:@"Saving" forIndexPath:indexPath];
    
    [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
        
        NSString *path = [ColorImageDownloader storeImage:image named:name];
        
        NSMutableArray *mutablePhotosData = [NSMutableArray arrayWithArray:self.photoData];
        NSMutableArray *mutablePhotoData = [NSMutableArray arrayWithArray:self.photoData[indexPath.row]];
        mutablePhotoData[1] = path;
        mutablePhotoData[2] = @(StorageLocal);
        mutablePhotosData[indexPath.row] = [mutablePhotoData copy];
        self.photoData = [mutablePhotosData copy];
        [[NSUserDefaults standardUserDefaults] setObject:self.photoData forKey:SAMPLE_PHOTO_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
        UIImage *retrieveImage = [ColorImageDownloader getImageNamed:path];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            [self.delegate setDetailObject:retrieveImage forIndexPath:indexPath];
        }];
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
    if ([[self loadedDetailObjects][indexPath.row] isEqual:MUST_DOWNLOAD_TEXT]) {
        // download image
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        [self.delegate setDetailObject:@(0) forIndexPath:indexPath];
        NSURL *url = [NSURL URLWithString:self.photoData[indexPath.row][1]];
        NSString *name = [[url lastPathComponent] substringToIndex:[[url lastPathComponent] rangeOfString:@"."].location];
        __block NSUInteger totalBytes = 100000;
        __block NSUInteger loadedBytes = 0;
        [ColorImageDownloader downloadImageForURL:url completionBlock:^(UIImage *image, NSUInteger bytes) {
            [self.delegate setDetailObject:@(1) forIndexPath:indexPath];
            [self storeImage:image named:name forIndexPath:indexPath];
        } progressBlocks:^(NSUInteger bytesLoaded) {
            loadedBytes += bytesLoaded;
            double progress = ((double)loadedBytes)/totalBytes;
            [self.delegate setDetailObject:@(progress) forIndexPath:indexPath];
        } :^(NSUInteger bytesTotal) {
            if (bytesTotal > 0) totalBytes = bytesTotal;
            double progress = ((double)loadedBytes)/totalBytes;
            [self.delegate setDetailObject:@(progress) forIndexPath:indexPath];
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
    return [object isEqual:MUST_DOWNLOAD_TEXT] || [object isKindOfClass:[UIImage class]];
}

@end
