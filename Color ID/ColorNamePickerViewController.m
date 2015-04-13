//
//  ColorNamePickerViewController.m
//  Color ID
//
//  Created by Lee Danilek on 6/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ColorNamePickerViewController.h"
#import "NSString+Compare.h"
#import "NSArray+Sorting.h"
#import "UIColor+Naming.h"

@interface ColorNamePickerViewController () <UITableViewDelegate, UITableViewDataSource> {
    BOOL onScreen;
}

@property (strong, nonatomic) NSArray *searchResults;

@end

@implementation ColorNamePickerViewController

@synthesize delegate=_delegate;

@synthesize searchResultsTableView=_searchResultsTableView;

@synthesize searchResults=_searchResults;

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    [self displaySearch:searchText];
}

- (NSArray *)searchFor:(NSString *)text {
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:self.colorOptions.count];
    
    for (NSString *color in self.colorOptions) {
        if ([[color lowercaseString] rangeOfString:[text lowercaseString]].length) {
            [colors addObject:color];
        }
    }
    if (!colors.count) {
        colors=[[self colorOptions] mutableCopy];
    }
    NSArray *search = [[colors copy] sortedArrayWithOptions:NSSortConcurrent usingComparator:^NSComparisonResult(NSString *first, NSString *second) {
        NSComparisonResult result = NSOrderedSame;
        int firstProximity = [first proximityToString:text];
        int secondProximity = [second proximityToString:text];
        if (firstProximity>secondProximity) {
            result=NSOrderedAscending;
        } else if (firstProximity<secondProximity) {
            result=NSOrderedDescending;
        }
        return result;
    }];
    return search;
}

- (NSArray *)searchResults {
    if (!_searchResults.count) {
        _searchResults=[[self.colorOptions allObjects] scrambled];
    }
    return _searchResults;
}

- (void)displaySearch:(NSString *)text {
    NSArray *results = [self searchFor:text];
    self.searchResults=results;
    [self.searchResultsTableView reloadData];
}

@synthesize colorOptions=_colorOptions;

@synthesize searchBar=_searchBar;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [self.delegate cancelSearch:self withPartialColor:searchBar.text];
}

- (BOOL)searchBarShouldEndEditing:(UISearchBar *)searchBar {
    return !onScreen;
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar
{
  [self.delegate cancelSearch:self withPartialColor:nil];
}

- (void)viewDidLoad
{
  //self.searchResultsTableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 20)];
    self.title = @"Search Colors by Name";
  self.searchBar.showsCancelButton = YES;
  //self.searchBar.returnKeyType = UIReturnKeyDone;
    onScreen=YES;
  self.edgesForExtendedLayout = UIRectEdgeNone;
    [self.searchBar becomeFirstResponder];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewWillAppear:(BOOL)animated
{
  [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    onScreen=NO;
    [self.searchBar resignFirstResponder];
    [super viewWillDisappear:animated];
}

- (void)viewDidUnload
{
    onScreen=NO;
    [self.searchBar resignFirstResponder];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return UIInterfaceOrientationIsPortrait(interfaceOrientation);
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.searchResults.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Hi"];
    cell.textLabel.text=nil;//to make background show through
    UILabel *newLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, [[UIScreen mainScreen] bounds].size.width, cell.bounds.size.height)];
    newLabel.text=[self.searchResults objectAtIndex:indexPath.row];
    //newLabel.textAlignment=UITextAlignmentCenter;
    newLabel.textAlignment = NSTextAlignmentCenter;
    newLabel.backgroundColor=[UIColor clearColor];
    [cell.contentView addSubview:newLabel];
    UIColor *color = [UIColor colorNamed:[self.searchResults objectAtIndex:indexPath.row]];
    UIColor *oppositeColor = [UIColor blackColor];
    newLabel.textColor=oppositeColor;
    UIView *backgroundView = [[UIView alloc] initWithFrame:cell.bounds];
    cell.backgroundView=backgroundView;
    cell.contentView.backgroundColor=color;
    cell.backgroundColor=color;
    cell.textLabel.backgroundColor=color;
    if ([color dark]) {
        newLabel.textColor=[UIColor whiteColor];
    }
    newLabel.font = [UIFont fontWithName:@"Futura-Medium" size:20];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *colorName = [self.searchResults objectAtIndex:indexPath.row];
    [self.delegate colorSearch:self pickedColor:colorName];
}

@end
