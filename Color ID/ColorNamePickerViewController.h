//
//  ColorNamePickerViewController.h
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>

@class ColorNamePickerViewController;

@protocol ColorSearchDelegate <NSObject>

- (void)colorSearch:(ColorNamePickerViewController *)search pickedColor:(NSString *)color;
- (void)cancelSearch:(ColorNamePickerViewController *)search withPartialColor:(NSString *)color;

@end

@interface ColorNamePickerViewController : UIViewController <UISearchBarDelegate>

@property (strong) NSSet *colorOptions;
@property (weak, nonatomic) IBOutlet UISearchBar *searchBar;
@property (weak, nonatomic) IBOutlet UITableView *searchResultsTableView;
@property (weak) id <ColorSearchDelegate> delegate;

@end
