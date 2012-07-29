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
    for (int index=0; index<self.count; index++) {
        [mutable exchangeObjectAtIndex:index withObjectAtIndex:rand()%self.count];
    }
    return [mutable copy];
}

@end
