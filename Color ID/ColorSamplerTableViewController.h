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

// set this to nil to reload
- (void)setDetailObjects:(NSArray *)objects;
- (NSArray *)detailObjects;
- (void)setDetailObject:(id)detailObject forIndexPath:(NSIndexPath *)indexPath;

@property (strong) NSArray *tableViewCells;

@property (strong, nonatomic) ColorPlistLoader *plistLoader;

@end

@interface ColorSamplerTableViewController : UITableViewController <PlistLoaderDelegate>

@property (weak) id <ColorSamplerDelegate> delegate;
- (void)setDetailObject:(id)detailObject forIndexPath:(NSIndexPath *)indexPath;

@end
