//
//  ColorWheelView.m
//  Color ID
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ColorWheelView.h"

@implementation ColorWheelView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
    }
    return self;
}


// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    rect = CGRectMake(3, 3, rect.size.width-6, rect.size.height-6);
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    CGPoint center = CGPointMake(rect.origin.x/2 + rect.size.width/2, rect.size.height/2);
    double(^radius)(double, double) = ^(double x, double y) {
        return sqrt((x-center.x)*(x-center.x)+(y-center.y)*(y-center.y));
    };
    double(^angle)(double, double) = ^(double x, double y) {
        double xDifference = x-center.x;
        double yDifference = y-center.y;
        if (xDifference<0) xDifference*=-1;
        if (yDifference<0) yDifference*=-1;
        double referenceRatio = yDifference/xDifference;
        double referenceAngle = atan(referenceRatio);
        double angle = referenceAngle;
        if ((x-center.x)<0) {
            if ((y-center.y)<0) {
                angle+=M_PI;
            } else {
                angle=M_PI-angle;
            }
        } else {
            if ((y-center.y)<0) {
                angle=2*M_PI-angle;
            }
        }
        return angle;
    };
    double rise = -1;
    double run = M_PI/3;
    double slope = (rise/run);
    double sixtyDegrees = M_PI/3;
    double(^colorForAngle)(double) = ^(double theta) {
        if (theta>sixtyDegrees) {
            return (double)0;
        } else {
            return slope*theta+1;
        }
    };
    double maxRadius = (rect.size.width-4)/2;
    UIColor *(^color)(double,double) = ^(double x, double y) {
        y = rect.size.height-y;
        UIColor *color;
        double currentRadius = radius(x,y);
        double alpha = currentRadius/maxRadius;//between 0 and 1 increasing linearly as radius increases
        if (currentRadius<maxRadius) {
            double currentAngle = angle(x,y);
            double red=0;
            double green=0;
            double blue=0;
            if ((currentAngle>M_PI/3.0)&&(currentAngle<M_PI)) {//green
                green=1;
                double angleFromRed = currentAngle-M_PI/3.0;
                double angleFromBlue = M_PI-currentAngle;
                red=colorForAngle(angleFromRed);
                blue = colorForAngle(angleFromBlue);
            } else if ((currentAngle>=M_PI)&&(currentAngle<5*M_PI/3.0)) {//blue
                blue=1;
                double angleFromRed = 5*M_PI/3.0-currentAngle;
                double angleFromGreen = currentAngle - M_PI;
                red= colorForAngle(angleFromRed);
                green=colorForAngle(angleFromGreen);
            } else {//red
                red=1;
                if (currentAngle>M_PI) {
                    currentAngle-=2*M_PI;//can be negative
                }
                double angleFromGreen = M_PI/3-currentAngle;
                currentAngle+=2*M_PI;
                double angleFromBlue = currentAngle-(5*M_PI/3);
                blue=colorForAngle(angleFromBlue);
                green=colorForAngle(angleFromGreen);
            }
            color = [UIColor colorWithRed:red green:green blue:blue alpha:alpha];
        }
        return color;
    };
    void(^drawPoint)(double,double) = ^(double x, double y) {
        UIGraphicsPushContext(context);
        CGContextBeginPath(context);
        
        UIColor *pointColor = color(x,y);
        [pointColor setStroke];
        if (pointColor) {
            CGContextAddRect(context, CGRectMake(x+.5, y+.5, 1/self.contentScaleFactor, 1/self.contentScaleFactor));
        }
        
        CGContextStrokePath(context);
        UIGraphicsPopContext();
    };
    double pixel = 1/self.contentScaleFactor;
    CGContextSetLineWidth(context, pixel);
    for (double x=0; x<rect.size.width; x+=pixel) {
        for (double y=0; y<rect.size.height; y+=pixel) {
            drawPoint(x,y);
        }
    }
    // Drawing code
    
}


@end
