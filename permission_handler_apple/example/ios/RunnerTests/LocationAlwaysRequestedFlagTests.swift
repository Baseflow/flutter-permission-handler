import CoreLocation
import Flutter
import XCTest
import permission_handler_apple

/// After the location authorization is reset, iOS shows the "Always" prompt again (#1602).
final class LocationAlwaysRequestedFlagTests: XCTestCase {
  // `Permission.locationAlways`, as encoded by permission_handler_platform_interface.
  private let locationAlways = 4

  // `PermissionStatus.denied`, see PermissionHandlerEnums.h.
  private let denied = 0

  private let alwaysRequestedKey = "org.baseflow.permission_handler_apple.permission_requested"

  override func tearDown() {
    UserDefaults.standard.removeObject(forKey: alwaysRequestedKey)
    super.tearDown()
  }

  func testNotDeterminedLocationForgetsThatAlwaysWasRequested() throws {
    try XCTSkipUnless(
      CLLocationManager.authorizationStatus() == .notDetermined,
      "Needs a simulator where the example app's location permission is not determined.")
    UserDefaults.standard.set(true, forKey: alwaysRequestedKey)

    let answered = expectation(description: "locationAlways permission status")
    PermissionHandlerPlugin().handle(
      FlutterMethodCall(methodName: "checkPermissionStatus", arguments: locationAlways)
    ) { result in
      XCTAssertEqual(result as? Int, self.denied)
      answered.fulfill()
    }
    wait(for: [answered], timeout: 10)

    XCTAssertFalse(
      UserDefaults.standard.bool(forKey: alwaysRequestedKey),
      "the Always request flag must not outlive a reset, or Always is never requested again")
  }
}
