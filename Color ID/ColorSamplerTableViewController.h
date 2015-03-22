//
//  ColorSamplerTableViewController.h
//  Color ID
//
//  Created by Lee Danilek on 3/21/15.
//  Copyright (c) 2015 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    StorageLocal, // full file path provided to location in NSPicturesDirectory
    StorageInternet, // full URL provided
    StorageProject // name of file in project, like ColorIcon.png
} FileStorageLocation;

#define SAMPLE_PHOTO_KEY @"Sample photos key"

@class ColorSamplerTableViewController;

@protocol ColorSamplerDelegate <NSObject>

- (void)colorSampler:(ColorSamplerTableViewController *)sampler choseImage:(UIImage *)image;

@end

@interface ColorSamplerTableViewController : UITableViewController

@property (weak) id <ColorSamplerDelegate> delegate;

@end
