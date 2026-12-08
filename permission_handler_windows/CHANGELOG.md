## 0.2.8

* Fixes `openAppSettings` throwing a `MissingPluginException`, and unknown methods returning `false` instead of `NotImplemented`.

## 0.2.7

* Checks Windows microphone permission status through `AppCapability::Create(L"microphone")` in `checkPermissionStatus` and `requestPermissions` instead of always returning granted.
* Maps `AppCapabilityAccessStatus::DeniedBySystem` to `PermissionStatus.permanentlyDenied` (`NEVER_ASK_AGAIN`) and validates integer arguments in `checkPermissionStatus`.

## 0.2.6

* Fixes compilation with `clang-cl` (LLVM) by explicitly wrapping the request results map in a `flutter::EncodableValue` before passing it to `result->Success()`.
* Iterates the requested permissions with a `size_t` index, fixing the signed/unsigned comparison that `/W4 /WX` builds turn into an error under `clang-cl`.

## 0.2.5

* Raises the minimum SDK to Dart 3.12 and Flutter 3.44.

## 0.2.4+1

* Migrates the example app from `package:flutter/material.dart`, which Flutter 3.47 deprecated, to `package:material_ui`.

## 0.2.4

* Lazily creates the Windows `Geolocator` only when checking location service status.

## 0.2.3

* Fixes the build with Visual Studio 2026 by dropping the `/await` compiler option. The plugin already compiles as C++20 and now uses standard coroutines.

## 0.2.2

* Added support for the new Android 17 permission `ACCESS_LOCAL_NETWORK`

## 0.2.1

* Updates the dependency on `permission_handler_platform_interface` to version 4.1.0 (SiriKit support is only available for iOS and macOS).

## 0.2.0

* Implements the `Permission.calendarWriteOnly` and `Permission.calendarFullAccess` permissions.
* Bumps `permission_handler_platform_interface` to version `4.0.0`.

## 0.1.3

* Adds the new Android 13 permission "BODY_SENSORS_BACKGROUND" to PermissionHandlerEnums.h.

## 0.1.2

* Adds the new Android 13 permissions "SCHEDULE_EXACT_ALARM, READ_MEDIA_IMAGES, READ_MEDIA_VIDEO and READ_MEDIA_AUDIO" to permission_constants.h.

## 0.1.1

* Adds the new Android 13 NEARBY_WIFI_DEVICES permission to permission_constants.h.

## 0.1.0

* Adds an initial implementation of Windows support for the permission_handler plugin.
