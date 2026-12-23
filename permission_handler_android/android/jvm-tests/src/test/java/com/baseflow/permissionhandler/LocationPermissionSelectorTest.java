package com.baseflow.permissionhandler;

import android.Manifest;
import java.util.List;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class LocationPermissionSelectorTest {
    private static final List<String> BACKGROUND =
        List.of(Manifest.permission.ACCESS_BACKGROUND_LOCATION);
    private static final List<String> FOREGROUND = List.of(
        Manifest.permission.ACCESS_COARSE_LOCATION,
        Manifest.permission.ACCESS_FINE_LOCATION);

    @Test
    void requestsForegroundWithBackgroundLocationOnAndroid10() {
        assertEquals(
            List.of(
                Manifest.permission.ACCESS_BACKGROUND_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION,
                Manifest.permission.ACCESS_FINE_LOCATION),
            LocationPermissionSelector.selectForAlwaysRequest(29, BACKGROUND, FOREGROUND));
    }

    @Test
    void requestsOnlyBackgroundLocationFromAndroid11() {
        for (int sdk : new int[] {30, 31, 33, 35, 37}) {
            assertEquals(
                BACKGROUND,
                LocationPermissionSelector.selectForAlwaysRequest(sdk, BACKGROUND, FOREGROUND),
                "sdk=" + sdk);
        }
    }

    @Test
    void requestsForegroundLocationOnceBeforeAndroid10() {
        for (int sdk : new int[] {24, 28}) {
            assertEquals(
                FOREGROUND,
                LocationPermissionSelector.selectForAlwaysRequest(sdk, FOREGROUND, FOREGROUND),
                "sdk=" + sdk);
        }
    }
}
