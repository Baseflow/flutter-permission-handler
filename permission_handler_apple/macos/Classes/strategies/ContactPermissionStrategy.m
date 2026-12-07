//
// Created by Razvan Lung(long1eu) on 2019-02-15.
// Copyright (c) 2019 The Chromium Authors. All rights reserved.
//

#import "ContactPermissionStrategy.h"

#if PERMISSION_CONTACTS

@implementation ContactPermissionStrategy

- (PermissionStatus)checkPermissionStatus:(PermissionGroup)permission {
    return [ContactPermissionStrategy permissionStatus];
}

- (void)checkServiceStatus:(PermissionGroup)permission completionHandler:(ServiceStatusHandler)completionHandler {
    completionHandler(ServiceStatusNotApplicable);
}

- (void)requestPermission:(PermissionGroup)permission completionHandler:(PermissionStatusHandler)completionHandler errorHandler:(PermissionErrorHandler)errorHandler {
    PermissionStatus status = [self checkPermissionStatus:permission];

    if (status != PermissionStatusDenied) {
        completionHandler(status);
        return;
    }

    [ContactPermissionStrategy requestPermissionsFromContactStore:completionHandler];
}

+ (PermissionStatus)permissionStatus {
    CNAuthorizationStatus status = [CNContactStore authorizationStatusForEntityType:CNEntityTypeContacts];

    switch (status) {
        case CNAuthorizationStatusNotDetermined:
            return PermissionStatusDenied;
        case CNAuthorizationStatusRestricted:
            return PermissionStatusRestricted;
        case CNAuthorizationStatusDenied:
            return PermissionStatusPermanentlyDenied;
        case CNAuthorizationStatusAuthorized:
            return PermissionStatusGranted;
        default:
            return PermissionStatusGranted;
    }
}

+ (void)requestPermissionsFromContactStore:(PermissionStatusHandler)completionHandler {
    CNContactStore *contactStore = [CNContactStore new];

    [contactStore requestAccessForEntityType:CNEntityTypeContacts completionHandler:^(BOOL granted, NSError *__nullable error) {
        if (granted) {
            const PermissionStatus updatedStatus = [self permissionStatus];
            completionHandler(updatedStatus);
        } else {
            completionHandler(PermissionStatusPermanentlyDenied);
        }
    }];
}
@end

#else

@implementation ContactPermissionStrategy
@end

#endif
