//
// Created by Razvan Lung(long1eu) on 2019-02-15.
// Copyright (c) 2019 The Chromium Authors. All rights reserved.
//

#import "LocationPermissionStrategy.h"

#if PERMISSION_LOCATION || PERMISSION_LOCATION_WHENINUSE || PERMISSION_LOCATION_ALWAYS

/// macOS has a single "authorized" location state: there is no separate
/// "When In Use" level, and `kCLAuthorizationStatusAuthorizedAlways` is what an
/// authorized app reports. `location`, `locationWhenInUse` and
/// `locationAlways` therefore share one status and one system prompt.
@implementation LocationPermissionStrategy {
    CLLocationManager *_locationManager;
    PermissionStatusHandler _permissionStatusHandler;
}

- (instancetype)initWithLocationManager {
    self = [super init];
    if (self) {
        _locationManager = [CLLocationManager new];
        _locationManager.delegate = self;
    }

    return self;
}

- (PermissionStatus)checkPermissionStatus:(PermissionGroup)permission {
    return [LocationPermissionStrategy permissionStatus:permission];
}

- (void)checkServiceStatus:(PermissionGroup)permission completionHandler:(ServiceStatusHandler)completionHandler {
    dispatch_async(dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        BOOL isEnabled = [CLLocationManager locationServicesEnabled];

        dispatch_async(dispatch_get_main_queue(), ^(void) {
            completionHandler(isEnabled ? ServiceStatusEnabled : ServiceStatusDisabled);
        });
    });
}

- (void)requestPermission:(PermissionGroup)permission completionHandler:(PermissionStatusHandler)completionHandler errorHandler:(PermissionErrorHandler)errorHandler {
    PermissionStatus status = [self checkPermissionStatus:permission];
    if (status != PermissionStatusDenied) {
        completionHandler(status);
        return;
    }

    if (![LocationPermissionStrategy hasUsageDescription]) {
        errorHandler(@"MISSING_USAGE_DESCRIPTION", @"To use location on macOS you need to define NSLocationUsageDescription or NSLocationWhenInUseUsageDescription in the app bundle's Info.plist file");
        return;
    }

    _permissionStatusHandler = completionHandler;
    [_locationManager requestWhenInUseAuthorization];
}

+ (BOOL)hasUsageDescription {
    NSBundle *bundle = [NSBundle mainBundle];
    // `requestWhenInUseAuthorization` shows no prompt without one of these.
    return [bundle objectForInfoDictionaryKey:@"NSLocationUsageDescription"] != nil ||
           [bundle objectForInfoDictionaryKey:@"NSLocationWhenInUseUsageDescription"] != nil;
}

// The delegate is also called with the current status when the manager is
// created and when the prompt opens, both `NotDetermined`. The macOS location
// alert cannot be dismissed without a choice, so wait for a decided status.
- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (_permissionStatusHandler == nil || status == kCLAuthorizationStatusNotDetermined) {
        return;
    }

    [self completeWithStatus:[LocationPermissionStrategy determinePermissionStatus:status]];
}

- (void)completeWithStatus:(PermissionStatus)status {
    PermissionStatusHandler handler = _permissionStatusHandler;
    _permissionStatusHandler = nil;
    handler(status);
}

+ (PermissionStatus)permissionStatus:(PermissionGroup)permission {
    return [LocationPermissionStrategy determinePermissionStatus:[CLLocationManager authorizationStatus]];
}

+ (PermissionStatus)determinePermissionStatus:(CLAuthorizationStatus)authorizationStatus {
    switch (authorizationStatus) {
        case kCLAuthorizationStatusNotDetermined:
            return PermissionStatusDenied;
        case kCLAuthorizationStatusRestricted:
            return PermissionStatusRestricted;
        case kCLAuthorizationStatusDenied:
            return PermissionStatusPermanentlyDenied;
        case kCLAuthorizationStatusAuthorizedAlways:
            return PermissionStatusGranted;
        default:
            return PermissionStatusDenied;
    }
}

@end

#else

@implementation LocationPermissionStrategy
@end

#endif
