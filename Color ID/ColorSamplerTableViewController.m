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
@property (strong, nonatomic) NSOperationQueue *photoLoadingQueue;
@property (strong, nonatomic, readonly) NSArray *tableViewCells;

@end

#define CELL_IMAGE_TAG -1
#define CELL_PROGRESS_TAG -2
#define IMAGE_HEIGHT 38
#define IMAGE_WIDTH 90
#define IMAGE_PADDING 3

@implementation ColorSamplerTableViewController

- (NSArray *)tableViewCells
{
    static NSArray *cellsArray = nil;
    if (!cellsArray) {
        NSMutableArray *cells = [NSMutableArray arrayWithCapacity:self.photoData.count];
        for (int i = 0; i<self.photoData.count; i++) {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"somethin"];
            [cells addObject:cell];
            UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - IMAGE_PADDING - IMAGE_WIDTH, IMAGE_PADDING, IMAGE_WIDTH, IMAGE_HEIGHT)];
            imageView.tag = CELL_IMAGE_TAG;
            imageView.contentMode = UIViewContentModeScaleAspectFit;
            [cell.contentView addSubview:imageView];
            UIProgressView *progressView = [[UIProgressView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 2)];
            progressView.tag = CELL_PROGRESS_TAG;
            [cell.contentView addSubview:progressView];
            
            id detailObject = [self loadedDetailObjects][i];
            if ([detailObject isKindOfClass:[UIImage class]]) {
                [self resizeImage:detailObject forCell:cell];
            } else {
                imageView.image = nil;
            }
            if ([detailObject isKindOfClass:[NSNumber class]]) {
                progressView.progress = [detailObject doubleValue];
                progressView.alpha = progressView.progress < 0.999;
            } else {
                progressView.alpha = 0;
            }
            
            cell.detailTextLabel.text = [detailObject isKindOfClass:[NSString class]] ? detailObject : @" ";
            cell.detailTextLabel.text = [detailObject isKindOfClass:[NSNumber class]] ? [NSString stringWithFormat:@"%d%%", (int)([detailObject doubleValue]*100)] : cell.detailTextLabel.text;
            cell.textLabel.text = self.photoData[i][0];
            
            cell.textLabel.font = [UIFont fontWithName:@"Futura-Medium" size:cell.textLabel.font.pointSize];
        }
        cellsArray = [cells copy];
    }
    return cellsArray;
}

- (NSOperationQueue *)photoLoadingQueue
{
    if (!_photoLoadingQueue) {
        _photoLoadingQueue = [[NSOperationQueue alloc] init];
    }
    return _photoLoadingQueue;
}

#define MUST_DOWNLOAD_TEXT @"Download"

- (void)cancel
{
    [self.delegate samplerCanceled:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"Choose Sample Image";
    
    self.navigationController.toolbarHidden = NO;
    
    self.photoData = [self samplePhotoData];
    
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 11, self.view.bounds.size.width, 40)];
    label.text = @"* right side is colorblind";
    label.font = [UIFont fontWithName:@"Futura-Medium" size:18];
    label.backgroundColor = [UIColor clearColor];
    label.textColor = [UIColor colorWithRed:157.0/255.0 green:157.0/255.0 blue:157.0/255.0 alpha:1.0];
    label.textAlignment = NSTextAlignmentLeft;
    UIBarButtonItem *labelButton = [[UIBarButtonItem alloc] initWithCustomView:label];
    self.toolbarItems = @[labelButton];
    
    if (!self.navigationController.popoverPresentationController) {
        UIBarButtonItem *cancel = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancel)];
        self.navigationItem.rightBarButtonItem = cancel;
    }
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

- (void)indexHasBumData:(int)indexWithBumData
{
    // mustRedownloadPhotoAtIndex:indexWithBumData];
    NSMutableArray *mutablePhotosData = [NSMutableArray arrayWithArray:self.photoData];
    [mutablePhotosData removeObjectAtIndex:indexWithBumData];
    self.photoData = [mutablePhotosData copy];
    [[NSUserDefaults standardUserDefaults] setObject:self.photoData forKey:SAMPLE_PHOTO_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
    self.photoData = [self samplePhotoData];
    [self.delegate setDetailObjects:nil]; // will reload
}

// do not put in getter because want to be threadsafe
- (NSArray *)loadedDetailObjects
{
    if (!self.delegate.detailObjects) {
        NSMutableArray *detailObjects = [NSMutableArray array];
        int index = 0;
        __block BOOL foundBumData = NO;
        for (NSArray *photoData in self.photoData) {
            switch ([photoData[2] intValue]) {
                case StorageInternet:
                    [detailObjects addObject:MUST_DOWNLOAD_TEXT];
                    break;
                    
                case StorageLocal:
                {
                    NSString *name = photoData[1];
                    [detailObjects addObject:@"Loading"];
                    [self.photoLoadingQueue addOperationWithBlock:^{
                        UIImage *downloaded = [ColorImageDownloader getImageNamed:name];
                        if (foundBumData) return;
                        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                            if (downloaded) {
                                [self.delegate setDetailObject:downloaded forIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
                            } else {
                                foundBumData = YES;
                                [self indexHasBumData:index];
                            }
                        }];
                    }];
                }
                    break;
                    
                case StorageProject:
                    [detailObjects addObject:[UIImage imageNamed:photoData[1]]];
                    break;
                    
                default:
                    break;
            }
            index++;
        }
        [self.delegate setDetailObjects:[detailObjects copy]];
    }
    return self.delegate.detailObjects;
}

- (NSArray *)samplePhotoData {
    
    NSMutableArray *basePhotoData;
    basePhotoData = [@[
                       @[@"Color Wheel", @"ColorIcon", @(StorageProject)],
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
    UITableViewCell *cell = self.tableViewCells[indexPath.row];
    
    return cell;
}

- (void)resizeImage:(UIImage *)image forCell:(UITableViewCell *)cell
{
    [self.photoLoadingQueue addOperationWithBlock:^{
        CGFloat newHeight = image.size.height;
        CGFloat newWidth = image.size.width;
        CGFloat scaleToHeight = IMAGE_HEIGHT/newHeight;
        CGFloat scaleToWidth = IMAGE_WIDTH/newWidth;
        scaleToHeight = scaleToWidth = MIN(scaleToWidth, scaleToHeight);
        UIImage *resized = [self.class imageWithImage:image scaledToSize:CGSizeMake(newWidth*scaleToWidth, newHeight*scaleToHeight)];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            UIImageView *imageView = (UIImageView *)[cell.contentView viewWithTag:CELL_IMAGE_TAG];
            imageView.image = resized; // NOTE: THIS IS EXTRAORDINARILY SLOW FOR BIG IMAGES (disrupting scrolling). THEREFORE SHRINK IMAGES FIRST
            cell.detailTextLabel.text = @" ";
        }];
    }];
}

// sets text or image to be on screen in the right place
- (void)setDetailObject:(id)detailObject forIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = self.tableViewCells[indexPath.row];
    if ([detailObject isKindOfClass:[UIImage class]]) {
        [self resizeImage:detailObject forCell:cell];
    } else {
        cell.detailTextLabel.text = [detailObject isKindOfClass:[NSString class]] ? detailObject : @" ";
        cell.detailTextLabel.text = [detailObject isKindOfClass:[NSNumber class]] ? [NSString stringWithFormat:@"%d%%", (int)([detailObject doubleValue]*100)] : cell.detailTextLabel.text;
        if ([detailObject isKindOfClass:[NSNumber class]]) {
            [self setProgress:[detailObject floatValue] forIndexPath:indexPath];
        } else {
            [self setProgress:nanf("download failed") forIndexPath:indexPath];
        }
    }
}

+ (UIImage *)imageWithImage:(UIImage *)image scaledToSize:(CGSize)newSize {
    //UIGraphicsBeginImageContext(newSize);
    // In next line, pass 0.0 to use the current device's pixel scaling factor (and thus account for Retina resolution).
    // Pass 1.0 to force exact pixel size.
    UIGraphicsBeginImageContextWithOptions(newSize, NO, 0.0);
    [image drawInRect:CGRectMake(0, 0, newSize.width, newSize.height)];
    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return newImage;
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

// set to NaN to hide progress bar immediately
- (void)setProgress:(float)progress forIndexPath:(NSIndexPath *)indexPath
{
    UIProgressView *progressView = (UIProgressView *)[[self.tableView cellForRowAtIndexPath:indexPath].contentView viewWithTag:CELL_PROGRESS_TAG];
    if (isnan(progress)) {
        progressView.progress = 0;
        progressView.alpha = 0;
    } else {
        progressView.progress = progress;
        progressView.alpha = progress < 0.999;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    id detailObject = [self loadedDetailObjects][indexPath.row];
    if ([detailObject isEqual:MUST_DOWNLOAD_TEXT]) {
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
        } failureBlock:^(NSError *error) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Connection Failure" message:error.localizedDescription preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"Ok" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                [self.delegate setDetailObject:MUST_DOWNLOAD_TEXT forIndexPath:indexPath];
            }]];
            [self presentViewController:alert animated:YES completion:nil];
            [self.delegate setDetailObject:@"Download Failed" forIndexPath:indexPath];
        }];
    } else if ([detailObject isKindOfClass:[UIImage class]]) {
        // return image
        [self.delegate colorSampler:self choseImage:detailObject];
    }
}

- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object = [self loadedDetailObjects][indexPath.row];
    return [object isEqual:MUST_DOWNLOAD_TEXT] || [object isKindOfClass:[UIImage class]];
}

@end
