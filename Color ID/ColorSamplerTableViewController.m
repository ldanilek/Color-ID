//
//  ColorSamplerTableViewController.m
//  Color ID
//
//  Created by Lee Danilek on 3/21/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import "ColorSamplerTableViewController.h"
#import "ColorImageDownloader.h"
#import "ColorPlistLoader.h"

@interface ColorSamplerTableViewController ()

@property (strong) NSArray *photoData;
@property (strong, nonatomic) NSOperationQueue *photoLoadingQueue;

@end

#define CELL_IMAGE_TAG -1
#define CELL_PROGRESS_TAG -2
#define IMAGE_HEIGHT 38
#define IMAGE_WIDTH 90
#define IMAGE_PADDING 3

@implementation ColorSamplerTableViewController

- (void)reload {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [self.tableView reloadData];
    }];
}

// only reload one at a time if possible. this way the others remain interactive
- (void)reloadAtIndex:(int)index {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:0]] withRowAnimation:UITableViewRowAnimationNone];
    }];
}

- (NSArray *)shrunkenImages {
    if (self.delegate.shrunkenImages.count < [self loadedDetailObjects].count) {
        NSMutableArray *images = [NSMutableArray array];
        int i = 0;
        for (UIImage *object in [self loadedDetailObjects]) {
            if ([object isKindOfClass:[UIImage class]]) {
                [self resizeImage:object forIndex:i];
            }
            [images addObject:[NSNull null]];
            i++;
        }
        self.delegate.shrunkenImages = images;
    }
    return self.delegate.shrunkenImages;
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

- (void)plistLoaderNamed:(NSString *)name updatedPlist:(NSDictionary *)plist
{
    self.photoData = [self samplePhotoDataFromPlist:plist];
    self.delegate.detailObjects = nil;
    self.delegate.detailObjects = [[self loadedDetailObjects] mutableCopy];
    if (self.delegate.shrunkenImages.count) {
        self.delegate.shrunkenImages = nil;
        [self shrunkenImages];
    }
    [self.delegate fullReloadSampler];
    //[self.tableView performSelector:@selector(reloadData) withObject:nil afterDelay:0.1];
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
    if (self.delegate.detailObjects.count != self.photoData.count) {
        NSLog(@"Loading Detail Objects");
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
                                self.delegate.detailObjects[index] = downloaded;
                                [self resizeImage:downloaded forIndex:index];
                                [self.delegate reloadSamplerAtIndex:index];
                            } else {
                                foundBumData = YES;
                                [self indexHasBumData:index];
                            }
                        }];
                    }];
                }
                    break;
                    
                case StorageProject:
                    [detailObjects addObject:[UIImage imageNamed:photoData[1]] ?: MUST_DOWNLOAD_TEXT];
                    break;
                    
                default:
                    break;
            }
            index++;
        }
        [self.delegate setDetailObjects:detailObjects];
    }
    return self.delegate.detailObjects;
}



- (NSArray *)samplePhotoData {
    return [self samplePhotoDataFromPlist:nil];
}

- (NSArray *)samplePhotoDataFromPlist:(NSDictionary *)plist {
    if (!plist) plist = self.delegate.plistLoader.plist;
    NSMutableArray *basePhotoData;
    basePhotoData = [plist[@"Photos"] mutableCopy];
    NSArray *photoNamesToDelete = plist[@"ToDelete"];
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
            // search for name in names to delete. if name exists, remove it
            if ([photoNamesToDelete containsObject:photoData[i][0]]) {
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
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"somethin"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"somethin"];

    UIImageView *imageView;
    if (!(imageView = (UIImageView *)[cell.contentView viewWithTag:CELL_IMAGE_TAG])) {
        imageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - IMAGE_PADDING - IMAGE_WIDTH, IMAGE_PADDING, IMAGE_WIDTH, IMAGE_HEIGHT)];
        imageView.contentMode = UIViewContentModeScaleAspectFit;
        imageView.tag = CELL_IMAGE_TAG;
        [cell.contentView addSubview:imageView];
    }
    
    UIProgressView *progressView;
    if (!(progressView = (UIProgressView *)[cell.contentView viewWithTag:CELL_PROGRESS_TAG])) {
        progressView = [[UIProgressView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 2)];
        progressView.tag = CELL_PROGRESS_TAG;
        [cell.contentView addSubview:progressView];
    }
    
    id detailObject = self.delegate.detailObjects[indexPath.row];
    
    if ([detailObject isKindOfClass:[UIImage class]]) {
        UIImage *image = self.shrunkenImages[indexPath.row];
        if ([image isKindOfClass:[UIImage class]]) {
            imageView.image = image;
            cell.detailTextLabel.text = @" ";
        } else {
            imageView.image = nil;
            cell.detailTextLabel.text = @"Loading";
        }
    } else {
        imageView.image = nil;
    }
    
    if ([detailObject isKindOfClass:[NSNumber class]]) {
        progressView.progress = [detailObject doubleValue];
        progressView.alpha = progressView.progress < 0.999;
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%d%%", (int)([detailObject doubleValue]*100)];
    } else {
        progressView.alpha = 0;
    }
    
    if ([detailObject isKindOfClass:[NSString class]]) {
        cell.detailTextLabel.text = detailObject;
    }
    
    cell.textLabel.text = self.photoData[indexPath.row][0];
    cell.textLabel.font = [UIFont fontWithName:@"Futura-Medium" size:cell.textLabel.font.pointSize];
    
    return cell;
}

- (void)resizeImage:(UIImage *)image forIndex:(int)index
{
    [self.photoLoadingQueue addOperationWithBlock:^{
        CGFloat newHeight = image.size.height;
        CGFloat newWidth = image.size.width;
        CGFloat scaleToHeight = IMAGE_HEIGHT/newHeight;
        CGFloat scaleToWidth = IMAGE_WIDTH/newWidth;
        scaleToHeight = scaleToWidth = MIN(scaleToWidth, scaleToHeight);
        UIImage *resized = [self.class imageWithImage:image scaledToSize:CGSizeMake(newWidth*scaleToWidth, newHeight*scaleToHeight)];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            if (index < self.delegate.shrunkenImages.count) {
                self.delegate.shrunkenImages[index] = resized;
                [self.delegate reloadSamplerAtIndex:index];
            }
        }];
    }];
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
    self.delegate.detailObjects[indexPath.row] = @"Saving";
    [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
    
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
        self.delegate.detailObjects[indexPath.row] = retrieveImage;
        [self resizeImage:retrieveImage forIndex:(int)indexPath.row];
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
        self.delegate.detailObjects[indexPath.row] = @(0);
        [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
        NSURL *url = [NSURL URLWithString:self.photoData[indexPath.row][1]];
        NSString *name = [[url lastPathComponent] stringByDeletingPathExtension];
        if (name.length == 0) name = [[NSUUID UUID] UUIDString];
        __block NSUInteger totalBytes = 100000;
        __block NSUInteger loadedBytes = 0;
        [ColorImageDownloader downloadImageForURL:url completionBlock:^(UIImage *image, NSUInteger bytes) {
            self.delegate.detailObjects[indexPath.row] = @(1);
            [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
            [self storeImage:image named:name forIndexPath:indexPath];
        } progressBlocks:^(NSUInteger bytesLoaded) {
            loadedBytes += bytesLoaded;
            double progress = ((double)loadedBytes)/totalBytes;
            self.delegate.detailObjects[indexPath.row] = @(progress);
            [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
        } :^(NSUInteger bytesTotal) {
            if (bytesTotal > 0) totalBytes = bytesTotal;
            double progress = ((double)loadedBytes)/totalBytes;
            self.delegate.detailObjects[indexPath.row] = @(progress);
            [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
        } failureBlock:^(NSError *error) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Connection Failure" message:error.localizedDescription preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"Ok" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                self.delegate.detailObjects[indexPath.row] = MUST_DOWNLOAD_TEXT;
                [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
            }]];
            [self presentViewController:alert animated:YES completion:nil];
            self.delegate.detailObjects[indexPath.row] = @"Download Failed";
            [self.delegate reloadSamplerAtIndex:(int)indexPath.row];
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

- (void)deleteImageAtIndex:(int)index {
    NSArray *photoData = self.photoData[index];
    if ([photoData[2] intValue] == StorageLocal) {
        [ColorImageDownloader removeImageNamed:photoData[1]];
    }
    
    NSMutableArray *mutablePhotosData = [NSMutableArray arrayWithArray:self.photoData];
    [mutablePhotosData removeObjectAtIndex:index];
    self.photoData = [mutablePhotosData copy];
    [[NSUserDefaults standardUserDefaults] setObject:self.photoData forKey:SAMPLE_PHOTO_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self.delegate.detailObjects removeObjectAtIndex:index];
    [self.delegate.shrunkenImages removeObjectAtIndex:index];
    [self.delegate fullReloadSampler];
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        [self deleteImageAtIndex:(int)indexPath.row];
    }
}

@end
