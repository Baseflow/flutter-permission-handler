# permission_handler_android

[![pub package](https://img.shields.io/pub/v/permission_handler_android.svg)](https://pub.dartlang.org/packages/permission_handler_android) [![Build status](https://github.com/Baseflow/flutter-permission-handler/actions/workflows/permission_handler_ci.yaml/badge.svg?branch=main)](https://github.com/Baseflow/flutter-permission-handler/actions/workflows/permission_handler_ci.yaml) [![style: flutter lints](https://img.shields.io/badge/style-flutter_lints-40c4ff.svg)](https://pub.dev/packages/flutter_lints)

The official Android implementation of the [permission_handler](https://pub.dev/packages/permission_handler) plugin by [Baseflow](https://baseflow.com).

## Usage

Since version 9.1.0 of the [permission_handler](https://pub.dev/packages/permission_handler) plugin this is the endorsed Android implementation. This means it will automatically be added to your dependencies when you depend on `permission_handler: ^9.1.0` in your applications pubspec.yaml.

More detailed instructions on using the API can be found in the [README.md](../permission_handler/README.md) of the [permission_handler](https://pub.dev/packages/permission_handler) package.

### Body sensors on Android 16

Android 16 (API level 36) [replaced the body sensors permissions](https://developer.android.com/about/versions/16/behavior-changes-16#health-fitness-permissions) with health permissions for apps that target API level 36 or higher. Which permission is requested depends on both the device and the `targetSdk` of your app:

| Permission | Device and `targetSdk` are both 36 or higher | Otherwise |
|---|---|---|
| `Permission.sensors` | `android.permission.health.READ_HEART_RATE` | `android.permission.BODY_SENSORS` |
| `Permission.sensorsAlways` | `android.permission.health.READ_HEALTH_DATA_IN_BACKGROUND` | `android.permission.BODY_SENSORS_BACKGROUND` |

If your app targets API level 36 or higher, declare both sets in the `AndroidManifest.xml`. Leave out the background permissions if you don't use `Permission.sensorsAlways`:

```xml
<uses-permission android:name="android.permission.BODY_SENSORS" android:maxSdkVersion="35" />
<uses-permission android:name="android.permission.BODY_SENSORS_BACKGROUND" android:maxSdkVersion="35" />
<uses-permission android:name="android.permission.health.READ_HEART_RATE" />
<uses-permission android:name="android.permission.health.READ_HEALTH_DATA_IN_BACKGROUND" />
```

Health permissions also require an activity that [shows the privacy policy of your app](https://developer.android.com/health-and-fitness/health-connect/get-started#show-privacy-policy). Without it, Android denies the request without showing a dialog. Declare it inside the `<application>` element, and point `targetActivity` to the activity that shows the policy:

```xml
<activity-alias
    android:name="ViewPermissionUsageActivity"
    android:exported="true"
    android:targetActivity=".PermissionsRationaleActivity"
    android:permission="android.permission.START_VIEW_PERMISSION_USAGE">
    <intent-filter>
        <action android:name="android.intent.action.VIEW_PERMISSION_USAGE" />
        <category android:name="android.intent.category.HEALTH_PERMISSIONS" />
    </intent-filter>
</activity-alias>
```

Request `Permission.sensorsAlways` only after `Permission.sensors` is granted. Otherwise Android denies it without showing a dialog.

## Issues

Please file any issues, bugs, or feature requests as an issue on our [GitHub](https://github.com/Baseflow/flutter-permission-handler/issues) page. Commercial support is available, you can contact us at <hello@baseflow.com>.

## Want to contribute

If you would like to contribute to the plugin (e.g. by improving the documentation, solving a bug, or adding a cool new feature), please carefully review our [contribution guide](../CONTRIBUTING.md) and send us your [pull request](https://github.com/Baseflow/flutter-permission-handler/pulls).

## Author

This permission_handler plugin for Flutter is developed by [Baseflow](https://baseflow.com).
