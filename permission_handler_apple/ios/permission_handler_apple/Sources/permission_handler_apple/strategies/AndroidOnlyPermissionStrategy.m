//
//  AndroidOnlyPermissionStrategy.m
//  permission_handler_apple
//

#import "AndroidOnlyPermissionStrategy.h"

@implementation AndroidOnlyPermissionStrategy

- (PermissionStatus)checkPermissionStatus:(PermissionGroup)permission {
    return PermissionStatusGranted;
}

- (void)requestPermission:(PermissionGroup)permission completionHandler:(PermissionStatusHandler)completionHandler errorHandler:(PermissionErrorHandler)errorHandler {
    completionHandler(PermissionStatusGranted);
}

@end
