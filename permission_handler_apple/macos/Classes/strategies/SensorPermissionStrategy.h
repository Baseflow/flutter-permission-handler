//
// Created by Razvan Lung(long1eu) on 2019-02-15.
// Copyright (c) 2019 The Chromium Authors. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "UnknownPermissionStrategy.h"

/// CoreMotion's activity APIs are not available on macOS, so this permission is reported the same
/// way as an unknown one.
@interface SensorPermissionStrategy : UnknownPermissionStrategy
@end
