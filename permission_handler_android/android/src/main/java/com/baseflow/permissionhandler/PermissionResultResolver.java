package com.baseflow.permissionhandler;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.function.IntUnaryOperator;

/** Android returns one runtime batch and a separate activity result per special permission. */
final class PermissionResultResolver {
    private final List<Integer> runtimeGroups = new ArrayList<>();
    private final List<Integer> specialCodes = new ArrayList<>();

    void addRuntime(int group) {
        runtimeGroups.add(group);
    }

    void addSpecial(int requestCode) {
        specialCodes.add(requestCode);
    }

    boolean finishSpecial(int requestCode) {
        return specialCodes.remove(Integer.valueOf(requestCode));
    }

    boolean hasRuntime() {
        return !runtimeGroups.isEmpty();
    }

    boolean isPending() {
        return hasRuntime() || !specialCodes.isEmpty();
    }

    void finishRuntime() {
        runtimeGroups.clear();
    }

    void cancelRuntime(
        Map<Integer, Integer> requestResults,
        IntUnaryOperator currentStatusResolver
    ) {
        for (Integer permission : runtimeGroups) {
            if (!requestResults.containsKey(permission)) {
                requestResults.put(permission, currentStatusResolver.applyAsInt(permission));
            }
        }
        finishRuntime();
    }
}
