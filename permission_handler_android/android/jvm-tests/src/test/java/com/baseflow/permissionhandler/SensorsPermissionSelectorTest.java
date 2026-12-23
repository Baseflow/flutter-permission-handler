package com.baseflow.permissionhandler;

import android.Manifest;
import android.health.connect.HealthPermissions;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class SensorsPermissionSelectorTest {
    @Test
    void usesHealthPermissionsOnlyWhenDeviceAndTargetAreAndroid16OrLater() {
        for (int sdk : new int[] {33, 35, 36, 37}) {
            for (int target : new int[] {33, 35, 36, 37}) {
                boolean health = sdk >= 36 && target >= 36;
                String message = "sdk=" + sdk + ", target=" + target;

                assertEquals(
                    health ? HealthPermissions.READ_HEART_RATE : Manifest.permission.BODY_SENSORS,
                    SensorsPermissionSelector.select(sdk, target, Manifest.permission.BODY_SENSORS),
                    message);
                assertEquals(
                    health
                        ? HealthPermissions.READ_HEALTH_DATA_IN_BACKGROUND
                        : Manifest.permission.BODY_SENSORS_BACKGROUND,
                    SensorsPermissionSelector.select(
                        sdk, target, Manifest.permission.BODY_SENSORS_BACKGROUND),
                    message);
            }
        }
    }
}
