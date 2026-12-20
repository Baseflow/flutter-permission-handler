package com.baseflow.permissionhandler;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

class PermissionResultResolverTest {
    private static final int LOCATION = 3;
    private static final int CAMERA = 1;
    private static final int NOTIFICATION = 17;
    private static final int DENIED = 0;
    private static final int GRANTED = 1;

    private static final int OVERLAY_CODE = 42;
    private final PermissionResultResolver pending = new PermissionResultResolver();

    @Test
    void emptyResultResolvesRequestedPermissions() {
        List<Integer> requested = List.of(LOCATION, NOTIFICATION);
        Map<Integer, Integer> results = new HashMap<>();
        List<Integer> queried = new ArrayList<>();
        requested.forEach(pending::addRuntime);
        pending.cancelRuntime(
            results,
            permission -> {
                queried.add(permission);
                return DENIED;
            });

        assertEquals(requested, queried);
        assertEquals(Map.of(LOCATION, DENIED, NOTIFICATION, DENIED), results);
        assertFalse(pending.isPending());
    }

    @Test
    void emptyResultKeepsResultsAlreadyKnown() {
        Map<Integer, Integer> results = new HashMap<>();
        results.put(LOCATION, GRANTED);
        List<Integer> queried = new ArrayList<>();
        pending.addRuntime(LOCATION);
        pending.addRuntime(CAMERA);
        pending.cancelRuntime(
            results,
            permission -> {
                queried.add(permission);
                return DENIED;
            });

        assertEquals(List.of(CAMERA), queried);
        assertEquals(Map.of(LOCATION, GRANTED, CAMERA, DENIED), results);
        assertFalse(pending.isPending());
    }

    @Test
    void cancelledCameraWaitsForOverlayAndLateResultCannotFinishNextRequest() {
        Map<Integer, Integer> results = new HashMap<>();
        pending.addRuntime(CAMERA);
        pending.addSpecial(OVERLAY_CODE);
        pending.cancelRuntime(results, permission -> DENIED);
        assertEquals(Map.of(CAMERA, DENIED), results);
        assertFalse(pending.hasRuntime());
        assertTrue(pending.isPending());
        assertTrue(pending.finishSpecial(OVERLAY_CODE));
        assertFalse(pending.isPending());

        pending.addRuntime(LOCATION);
        assertFalse(pending.finishSpecial(OVERLAY_CODE));
        assertTrue(pending.isPending());
        pending.finishRuntime();
        assertFalse(pending.isPending());
    }

    @Test
    void overlayFirstStillWaitsForCamera() {
        pending.addSpecial(OVERLAY_CODE);
        pending.addRuntime(CAMERA);
        assertTrue(pending.finishSpecial(OVERLAY_CODE));
        assertTrue(pending.isPending());
        pending.cancelRuntime(new HashMap<>(), permission -> DENIED);
        assertFalse(pending.isPending());
    }

    @Test
    void emptyResultResolvesDuplicateRequestOnce() {
        Map<Integer, Integer> results = new HashMap<>();
        List<Integer> queried = new ArrayList<>();
        pending.addRuntime(LOCATION);
        pending.addRuntime(LOCATION);
        pending.cancelRuntime(
            results,
            permission -> {
                queried.add(permission);
                return DENIED;
            });

        assertEquals(List.of(LOCATION), queried);
        assertFalse(pending.isPending());
    }
}
