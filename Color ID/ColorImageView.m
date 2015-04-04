//
//  ColorImageView.m
//  Color ID
//
//  Created by Lee Danilek on 7/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ColorImageView.h"


@interface ColorImageView ()

@property (nonatomic) CGPoint rawLocationOfInterest; //without offset or zoom
@property BOOL animating;

@end

@implementation ColorImageView

@synthesize offsetOfImageView=_offsetOfImageView;
@synthesize locationOfInterest=_locationOfInterest;
@synthesize drawCrosshairs=_drawCrosshairs;

- (void)setRawLocationOfInterest:(CGPoint)rawLocationOfInterest
{
    _rawLocationOfInterest = rawLocationOfInterest;
    [self recalculateLocationOfInterest];
}

- (void)recalculateLocationOfInterest
{
    CGPoint location = self.rawLocationOfInterest;
    location.x *= self.zoomScaleOfImageView;
    location.y *= self.zoomScaleOfImageView;
    location.x -= self.offsetOfImageView.x;
    location.y -= self.offsetOfImageView.y;
    location.x += self.offsetDueToCentering.x;
    location.y += self.offsetDueToCentering.y;
    
    _locationOfInterest = location;
    [self eventuallySetNeedsDisplay];
}

- (void)eventuallySetNeedsDisplay {
    if (self.animating || self.doNotUpdate) {
        [self performSelector:@selector(eventuallySetNeedsDisplay) withObject:nil afterDelay:0.05];
    } else {
        [self setNeedsDisplay];
    }
}

- (void)setZoomScaleOfImageView:(CGFloat)zoomScaleOfImageView {
    _zoomScaleOfImageView = zoomScaleOfImageView;
    [self recalculateLocationOfInterest];
}

- (void)setOffsetDueToCentering:(CGPoint)offsetDueToCentering {
    _offsetDueToCentering = offsetDueToCentering;
    [self recalculateLocationOfInterest];
}

- (void)setOffsetOfImageView:(CGPoint)offsetOfImageView {
    _offsetOfImageView=offsetOfImageView;
    [self recalculateLocationOfInterest];
}

- (void)setDrawCrosshairs:(BOOL)drawCrosshairs {
    _drawCrosshairs=drawCrosshairs;
    self.animating = YES;
    [UIView animateWithDuration:0.1 delay:0 options:UIViewAnimationOptionCurveEaseIn|UIViewAnimationOptionBeginFromCurrentState animations:^{
        self.alpha = !!drawCrosshairs;
    } completion:^(BOOL finished){
        if (finished) {
            self.animating = NO;
            [self eventuallySetNeedsDisplay];
        }
    }];
}

- (void)setLocationOfInterest:(CGPoint)locationOfInterest {
    //use this to set rawLocation, which will then draw at new location
    
    locationOfInterest.x += self.offsetOfImageView.x;
    locationOfInterest.y += self.offsetOfImageView.y;
    locationOfInterest.x -= self.offsetDueToCentering.x;
    locationOfInterest.y -= self.offsetDueToCentering.y;
    locationOfInterest.x /= self.zoomScaleOfImageView;
    locationOfInterest.y /= self.zoomScaleOfImageView;
    
    self.rawLocationOfInterest = locationOfInterest;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.userInteractionEnabled=NO;//swipes, taps, pinches pass through.
        self.backgroundColor=[UIColor clearColor];
        self.drawCrosshairs = NO;
        self.zoomScaleOfImageView=1;
        self.offsetOfImageView=CGPointZero;
    }
    return self;
}

- (void)setColorAtPoint:(UIColor *)colorAtPoint
{
    _colorAtPoint = colorAtPoint;
    [self setNeedsDisplay];
}

#define CIRCLE_RADIUS 10

- (void)drawRect:(CGRect)rect {
    [super drawRect:rect];
    //if (self.drawCrosshairs) {
        CGContextRef context = UIGraphicsGetCurrentContext();
        CGContextSetLineWidth(context, 1); // 1 point wide. for 1-pixel wide, do 1/self.contentscalefactor
        [[UIColor blackColor] setStroke];
        [self.colorAtPoint setFill];
        CGContextBeginPath(context);
        //draw circle
        CGContextAddArc(context, self.locationOfInterest.x, self.locationOfInterest.y, CIRCLE_RADIUS, 0, 2*M_PI, 1);
        if (self.colorAtPoint) {
            CGContextFillPath(context);
            CGContextBeginPath(context);
            //draw circle
            CGContextAddArc(context, self.locationOfInterest.x, self.locationOfInterest.y, CIRCLE_RADIUS, 0, 2*M_PI, 1);
        }
        //draw lines to circle
        CGContextMoveToPoint(context, 0, self.locationOfInterest.y);
        CGContextAddLineToPoint(context, self.locationOfInterest.x-CIRCLE_RADIUS,self.locationOfInterest.y);
        CGContextMoveToPoint(context, self.locationOfInterest.x+CIRCLE_RADIUS, self.locationOfInterest.y);
        CGContextAddLineToPoint(context, rect.size.width, self.locationOfInterest.y);
        CGContextMoveToPoint(context, self.locationOfInterest.x, 0);
        CGContextAddLineToPoint(context, self.locationOfInterest.x, self.locationOfInterest.y-CIRCLE_RADIUS);
        CGContextMoveToPoint(context, self.locationOfInterest.x, self.locationOfInterest.y+CIRCLE_RADIUS);
        CGContextAddLineToPoint(context, self.locationOfInterest.x, rect.size.height);
        CGContextStrokePath(context);
    //}
}

@end
