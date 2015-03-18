//
//  ColorImageView.h
//  Color ID
//
//  Created by Lee Danilek on 7/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ColorImageView : UIView

@property (nonatomic) CGPoint locationOfInterest;
@property (nonatomic) BOOL drawCrosshairs;

@property (nonatomic) CGPoint offsetOfImageView;
@property (nonatomic) CGPoint offsetDueToCentering;
@property (nonatomic) CGFloat zoomScaleOfImageView;

@property (nonatomic, strong) UIColor *colorAtPoint;

//- (void)zoom:(double)scale aroundPoint:(CGPoint)point;

@end
