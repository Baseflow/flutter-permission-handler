import Flutter
import XCTest
import permission_handler_apple

/// `+[CLLocationManager authorizationStatus]` waits for a synchronous reply from
/// `locationd`. Method calls arrive on the main thread, so reading it there
/// parks the UI for seconds when `locationd` is slow to answer (issue #1557).
/// These tests call the plugin the way the Flutter engine does — on the main
/// thread.
final class LocationPermissionStrategyTests: XCTestCase {
  // `Permission.locationWhenInUse`, as encoded by permission_handler_platform_interface.
  private let locationWhenInUse = 5

  func testCheckLocationStatusDoesNotWaitOnTheMainThread() {
    XCTAssertTrue(Thread.isMainThread)
    // The status check goes through `+[PermissionManager checkPermissionStatus:result:]`,
    // which needs no manager instance.
    let plugin = PermissionHandlerPlugin()
    let answered = expectation(description: "location permission status")
    var handleReturned = false

    plugin.handle(FlutterMethodCall(methodName: "checkPermissionStatus", arguments: locationWhenInUse)) { result in
      XCTAssertTrue(
        handleReturned,
        "the status was resolved before handleMethodCall returned, i.e. the main thread waited for it")
      XCTAssertTrue(Thread.isMainThread, "the result must be delivered on the main thread")
      // The status depends on the authorization of the machine running the
      // tests, so only assert that a status came back.
      XCTAssertNotNil(result as? Int)
      answered.fulfill()
    }
    handleReturned = true

    wait(for: [answered], timeout: 10)
  }
}
