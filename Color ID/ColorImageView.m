//
//  ColorImageView.m
//  Color ID
//
//  Created by Lee Danilek on 7/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ColorImageView.h"


@interface ColorImageView ()

@property (nonatomic) double scale;

@end

@implementation ColorImageView

@synthesize offsetOfImageView=_offsetOfImageView;
@synthesize scale=_scale;
@synthesize locationOfInterest=_locationOfInterest;
@synthesize drawCrosshairs=_drawCrosshairs;

- (void)zoom:(double)scale aroundPoint:(CGPoint)point {
    //scale = 1+scale-self.scale;
    //self.scale=scale;
    double xFromCircle = point.x-self.locationOfInterest.x;
    double yFromCircle = point.y-self.locationOfInterest.y;
    double newXFromCircle = xFromCircle*scale;
    double newYFromCircle = yFromCircle*scale;
    double newX = point.x-newXFromCircle;
    double newY = point.y-newYFromCircle;
    self.locationOfInterest=CGPointMake(newX, newY);
}

- (void)setOffsetOfImageView:(CGPoint)offsetOfImageView {
    double xChange = offsetOfImageView.x-_offsetOfImageView.x;//new - old
    double yChange = offsetOfImageView.y-_offsetOfImageView.y;
    self.locationOfInterest=CGPointMake(self.locationOfInterest.x-xChange, self.locationOfInterest.y-yChange);
    _offsetOfImageView=offsetOfImageView;
}

- (void)setDrawCrosshairs:(BOOL)drawCrosshairs {
    [self setNeedsDisplay];
    _drawCrosshairs=drawCrosshairs;
}

- (void)setLocationOfInterest:(CGPoint)locationOfInterest {
    _locationOfInterest=locationOfInterest;
    [self setNeedsDisplay];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.userInteractionEnabled=NO;//swipes, taps, pinches pass through.
        self.backgroundColor=[UIColor clearColor];
        self.scale=1;
        self.offsetOfImageView=CGPointZero;
    }
    return self;
}

#define CIRCLE_RADIUS 10

- (void)drawRect:(CGRect)rect {
    [super drawRect:rect];
    if (self.drawCrosshairs) {
        CGContextRef context = UIGraphicsGetCurrentContext();
        CGContextSetLineWidth(context, 1/self.contentScaleFactor);
        [[UIColor blackColor] setStroke];
        CGContextBeginPath(context);
        //draw circle
        CGContextAddArc(context, self.locationOfInterest.x, self.locationOfInterest.y, CIRCLE_RADIUS, 0, 2*M_PI, 1);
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
    }
}

@end
