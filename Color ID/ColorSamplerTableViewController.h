//
//  ColorSamplerTableViewController.h
//  Color ID
//
//  Created by Lee Danilek on 3/21/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ColorPlistLoader.h"

typedef enum {
    StorageLocal, // full file path provided to location in NSPicturesDirectory
    StorageInternet, // full URL provided
    StorageProject // name of file in project, like ColorIcon.png
} FileStorageLocation;

#define SAMPLE_PHOTO_KEY @"Key for array of all sample photos"

@class ColorSamplerTableViewController;

@protocol ColorSamplerDelegate <NSObject>

- (void)colorSampler:(ColorSamplerTableViewController *)sampler choseImage:(UIImage *)image;
- (void)samplerCanceled:(ColorSamplerTableViewController *)sampler;

- (void)fullReloadSampler;
- (void)reloadSamplerAtIndex:(int)index;

// set this to nil to reload
@property (strong) NSMutableArray *detailObjects;

@property (strong) NSMutableArray *shrunkenImages; // for displaying only

@property (strong, nonatomic) ColorPlistLoader *plistLoader;

@end

@interface ColorSamplerTableViewController : UITableViewController <PlistLoaderDelegate>

@property (weak) id <ColorSamplerDelegate> delegate;
- (void)reload;
- (void)reloadAtIndex:(int)index;

@end
