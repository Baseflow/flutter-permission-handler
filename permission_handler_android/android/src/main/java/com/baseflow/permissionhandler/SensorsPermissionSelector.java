package com.baseflow.permissionhandler;

import android.Manifest;
import android.health.connect.HealthPermissions;
import android.os.Build;

/** Selects the manifest permission used for a body sensors permission group. */
final class SensorsPermissionSelector {
    private SensorsPermissionSelector() {}

    /**
     * Returns the permission that guards the same access as the provided {@code BODY_SENSORS} or
     * {@code BODY_SENSORS_BACKGROUND} permission. Android 16 replaced both with health permissions
     * for apps targeting Android 16 or later.
     */
    static String select(int sdkVersion, int targetSdkVersion, String permission) {
        if (sdkVersion < Build.VERSION_CODES.BAKLAVA ||
            targetSdkVersion < Build.VERSION_CODES.BAKLAVA) {
            return permission;
        }
        return permission.equals(Manifest.permission.BODY_SENSORS_BACKGROUND)
            ? HealthPermissions.READ_HEALTH_DATA_IN_BACKGROUND
            : HealthPermissions.READ_HEART_RATE;
    }
}
