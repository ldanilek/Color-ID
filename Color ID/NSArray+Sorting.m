//
//  NSArray+Sorting.m
//  Color ID
//
//  Created by Lee Danilek on 7/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "NSArray+Sorting.h"

@implementation NSArray (Sorting)

- (NSArray *)scrambled {
    NSMutableArray *mutable = [NSMutableArray arrayWithArray:self];
    for (NSUInteger index = mutable.count; index > 1; index--) {
        [mutable exchangeObjectAtIndex:index - 1 withObjectAtIndex:arc4random_uniform((uint32_t)index)];
    }
    return [mutable copy];
}

@end
