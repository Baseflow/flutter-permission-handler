package com.baseflow.permissionhandler;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertSame;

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

    @Test
    void emptyResultResolvesRequestedPermissionsAndRepliesOnce() {
        List<Integer> requested = List.of(LOCATION, NOTIFICATION);
        Map<Integer, Integer> results = new HashMap<>();
        List<Integer> queried = new ArrayList<>();
        List<Map<Integer, Integer>> replies = new ArrayList<>();

        PermissionResultResolver.completeWithCurrentStatuses(
            requested,
            results,
            permission -> {
                queried.add(permission);
                return DENIED;
            },
            replies::add);

        assertEquals(requested, queried);
        assertEquals(Map.of(LOCATION, DENIED, NOTIFICATION, DENIED), results);
        assertEquals(1, replies.size());
        assertSame(results, replies.get(0));
    }

    @Test
    void emptyResultKeepsResultsAlreadyKnown() {
        Map<Integer, Integer> results = new HashMap<>();
        results.put(LOCATION, GRANTED);
        List<Integer> queried = new ArrayList<>();
        List<Map<Integer, Integer>> replies = new ArrayList<>();

        PermissionResultResolver.completeWithCurrentStatuses(
            List.of(LOCATION, CAMERA),
            results,
            permission -> {
                queried.add(permission);
                return DENIED;
            },
            replies::add);

        assertEquals(List.of(CAMERA), queried);
        assertEquals(Map.of(LOCATION, GRANTED, CAMERA, DENIED), results);
        assertEquals(1, replies.size());
    }

    @Test
    void emptyResultWithoutCallbackDoesNotFail() {
        Map<Integer, Integer> results = new HashMap<>();

        PermissionResultResolver.completeWithCurrentStatuses(
            List.of(LOCATION),
            results,
            permission -> DENIED,
            null);

        assertEquals(Map.of(LOCATION, DENIED), results);
    }

    @Test
    void emptyResultResolvesDuplicateRequestOnce() {
        Map<Integer, Integer> results = new HashMap<>();
        List<Integer> queried = new ArrayList<>();
        List<Map<Integer, Integer>> replies = new ArrayList<>();

        PermissionResultResolver.completeWithCurrentStatuses(
            List.of(LOCATION, LOCATION),
            results,
            permission -> {
                queried.add(permission);
                return DENIED;
            },
            replies::add);

        assertEquals(List.of(LOCATION), queried);
        assertEquals(1, replies.size());
    }
}
