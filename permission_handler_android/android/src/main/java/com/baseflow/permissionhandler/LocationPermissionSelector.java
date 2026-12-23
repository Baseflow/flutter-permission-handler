package com.baseflow.permissionhandler;

import android.os.Build;
import java.util.ArrayList;
import java.util.List;

/** Selects the manifest permissions requested for the location always permission group. */
final class LocationPermissionSelector {
    private LocationPermissionSelector() {}

    static List<String> selectForAlwaysRequest(
        int sdkVersion,
        List<String> alwaysNames,
        List<String> foregroundNames
    ) {
        // Android Q denies a background request without a dialog unless foreground location is
        // granted or requested with it. Android R and later require separate requests.
        if (sdkVersion != Build.VERSION_CODES.Q) {
            return alwaysNames;
        }
        final List<String> names = new ArrayList<>(alwaysNames);
        names.addAll(foregroundNames);
        return names;
    }
}
