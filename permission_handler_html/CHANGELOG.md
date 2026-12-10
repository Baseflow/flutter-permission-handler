## 0.1.5+1

* Fixes `Permission.notification.request()` returning `PermissionStatus.permanentlyDenied` when the user dismisses the notification prompt without choosing. A dismissed prompt can be shown again, so it now returns `PermissionStatus.denied`, which matches what `Permission.notification.status` reports afterwards.
* Fixes `Permission.notification.request()` throwing a `TypeError` in browsers that do not expose the Notification API, such as Safari on iOS outside a Home Screen web app. It now returns `PermissionStatus.permanentlyDenied`, as the camera and microphone requests already do when `navigator.mediaDevices` is unavailable.

## 0.1.5

* Raises the minimum SDK to Dart 3.12 and Flutter 3.44.

## 0.1.4+2

* Migrates the example app from `package:flutter/material.dart`, which Flutter 3.47 deprecated, to `package:material_ui`.

## 0.1.4+1

* Replaces runtime-unsafe .isA<web.DOMException>() calls with Dart is web.DOMException checks to fix web release build failures. 

## 0.1.4+0

* Adds support for the new Android 17 permission `ACCESS_LOCAL_NETWORK`

## 0.1.3+5

- Updates the way how `window.navigator.mediaDevices` is accessed to keep supporting WASM.

## 0.1.3+4

- Fixes a bug causing the application to crash when running on HTTP protocol (not HTTPS or localhost) and the `window.navigator.mediaDevices` property is `null`.

## 0.1.3+3

- Safari < 16 compatibility: Don't crash on missing `window.navigator.permissions` property

## 0.1.3+2

- `web: 1.0.0` compatibility: `PermissionDescriptor` was removed in web package.

## 0.1.3+1

- Fixes the PermissionDescriptor Error when getting the permission status.

## 0.1.3

* Adds support for `web: ^1.0.0`

## 0.1.2

- Migrate to package:web and adding wasm support.

## 0.1.1

- Updates the dependency on `permission_handler_platform_interface` to version 4.1.0 (SiriKit support is only available for iOS and macOS).

## 0.1.0+2

- Fixes plugin initialization for non-https web app.
- Fixes location permission name.
- Improves error handling in the example app.

## 0.1.0+1

- Updates `permission_handler_platform_interface` dependency to version `^4.0.2`.

## 0.1.0

- Adds an initial implementation of Web support for the permission_handler plugin with camera, notifications, and microphone permissions available.
