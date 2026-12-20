package com.baseflow.permissionhandler;

import java.util.List;
import java.util.Map;
import java.util.function.Consumer;
import java.util.function.IntUnaryOperator;

/** Completes a permission request whose results were not reported by Android. */
final class PermissionResultResolver {
    private PermissionResultResolver() {}

    static void completeWithCurrentStatuses(
        List<Integer> requestedPermissions,
        Map<Integer, Integer> requestResults,
        IntUnaryOperator currentStatusResolver,
        Consumer<Map<Integer, Integer>> callback
    ) {
        for (Integer permission : requestedPermissions) {
            if (!requestResults.containsKey(permission)) {
                requestResults.put(permission, currentStatusResolver.applyAsInt(permission));
            }
        }
        if (callback != null) {
            callback.accept(requestResults);
        }
    }
}
