//
//  CriticalAlertsPermissionStrategy.m
//  permission_handler
//
//  Created by Neal Soni on 2021/6/8.
//

#import "CriticalAlertsPermissionStrategy.h"

#if PERMISSION_CRITICAL_ALERTS

@implementation CriticalAlertsPermissionStrategy

- (PermissionStatus)checkPermissionStatus:(PermissionGroup)permission {
  return [CriticalAlertsPermissionStrategy permissionStatus];
}

- (void)checkPermissionStatus:(PermissionGroup)permission completionHandler:(PermissionStatusHandler)completionHandler {
  [CriticalAlertsPermissionStrategy permissionStatusWithCompletionHandler:completionHandler];
}

- (void)checkServiceStatus:(PermissionGroup)permission completionHandler:(ServiceStatusHandler)completionHandler {
    completionHandler(ServiceStatusNotApplicable);
}

- (void)requestPermission:(PermissionGroup)permission completionHandler:(PermissionStatusHandler)completionHandler errorHandler:(PermissionErrorHandler)errorHandler {
  [CriticalAlertsPermissionStrategy permissionStatusWithCompletionHandler:^(PermissionStatus status) {
    // Continue on the main queue, where the request used to run synchronously.
    dispatch_async(dispatch_get_main_queue(), ^{
      if (status != PermissionStatusDenied) {
        completionHandler(status);
        return;
      }
      [CriticalAlertsPermissionStrategy requestAuthorizationWithCompletionHandler:completionHandler];
    });
  }];
}

+ (void)requestAuthorizationWithCompletionHandler:(PermissionStatusHandler)completionHandler {
  dispatch_async(dispatch_get_main_queue(), ^{
    {
      UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
      UNAuthorizationOptions authorizationOptions = 0;
      authorizationOptions += UNAuthorizationOptionCriticalAlert;
      [center requestAuthorizationWithOptions:(authorizationOptions) completionHandler:^(BOOL granted, NSError * _Nullable error) {
        if (error != nil || !granted) {
          completionHandler(PermissionStatusPermanentlyDenied);
          return;
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSApplication sharedApplication] registerForRemoteNotifications];
            completionHandler(PermissionStatusGranted);
        });
      }];
    }
  });
}

/// Blocking variant, kept for the synchronous `PermissionStrategy` contract.
/// It must not be called on the main thread: the settings may be delivered on
/// the main queue (recent OS releases do), and waiting there never returns.
/// `PermissionManager` uses `permissionStatusWithCompletionHandler:` instead.
+ (PermissionStatus)permissionStatus {
  __block PermissionStatus permissionStatus = PermissionStatusGranted;
  dispatch_semaphore_t sem = dispatch_semaphore_create(0);
  [[UNUserNotificationCenter currentNotificationCenter] getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings * _Nonnull settings) {
    permissionStatus = [CriticalAlertsPermissionStrategy permissionStatusFromSettings:settings];
    dispatch_semaphore_signal(sem);
  }];
  dispatch_semaphore_wait(sem, DISPATCH_TIME_FOREVER);

  return permissionStatus;
}

/// Reads the notification settings without blocking. `completionHandler` is
/// called on the queue that delivers the settings.
+ (void)permissionStatusWithCompletionHandler:(PermissionStatusHandler)completionHandler {
  [[UNUserNotificationCenter currentNotificationCenter] getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings * _Nonnull settings) {
    completionHandler([CriticalAlertsPermissionStrategy permissionStatusFromSettings:settings]);
  }];
}

/// `criticalAlertSetting` is a `UNNotificationSetting`, not a
/// `UNAuthorizationStatus`, so it is matched against its own enum.
+ (PermissionStatus)permissionStatusFromSettings:(UNNotificationSettings *)settings {
  switch (settings.criticalAlertSetting) {
    case UNNotificationSettingEnabled:
      return PermissionStatusGranted;
    case UNNotificationSettingDisabled:
      return PermissionStatusPermanentlyDenied;
    case UNNotificationSettingNotSupported:
    default:
      return PermissionStatusDenied;
  }
}

@end

#else

@implementation CriticalAlertsPermissionStrategy
@end

#endif
