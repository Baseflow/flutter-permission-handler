package com.baseflow.permissionhandler;

import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.fail;

class PermissionManagerTest {
    @Test
    void requestWhileAnotherIsPendingReportsTheSameErrorCodeAsIos() throws Exception {
        PermissionManager manager = new PermissionManager(null);
        Field pendingRequestCount = PermissionManager.class.getDeclaredField("pendingRequestCount");
        pendingRequestCount.setAccessible(true);
        pendingRequestCount.setInt(manager, 1);

        List<String> errorCodes = new ArrayList<>();
        manager.requestPermissions(
            List.of(PermissionConstants.PERMISSION_GROUP_MICROPHONE),
            results -> fail("The second request must not succeed."),
            (errorCode, errorDescription) -> errorCodes.add(errorCode));

        assertEquals(List.of("ERROR_ALREADY_REQUESTING_PERMISSIONS"), errorCodes);
        assertEquals(1, pendingRequestCount.getInt(manager));
    }
}
