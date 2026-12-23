import CoreLocation
import Flutter
import ObjectiveC
import XCTest
import permission_handler_apple

/// With Location Services off, iOS reports `denied` for every app, including
/// apps that never asked. These tests replace what `CLLocationManager` reports,
/// because a test cannot switch Location Services off.
final class LocationServicesDisabledTests: XCTestCase {
  // `Permission.location`, `.locationAlways` and `.locationWhenInUse`, as
  // encoded by permission_handler_platform_interface.
  private let locationPermissions = [3, 4, 5]

  // `.locationAlways` needs "When In Use" first, so it has no dialog of its own
  // while the status is not determined.
  private let dialogPermissions = [3, 5]

  // See PermissionHandlerEnums.h.
  private let denied = 0
  private let permanentlyDenied = 4

  private var restoreCoreLocation: [() -> Void] = []

  override func tearDown() {
    restoreCoreLocation.forEach { $0() }
    restoreCoreLocation = []
    super.tearDown()
  }

  func testDeniedWhileLocationServicesAreOff() {
    stubCoreLocation(status: .denied, servicesEnabled: false)

    for permission in locationPermissions {
      XCTAssertEqual(checkStatus(permission), denied, "status of \(permission)")
      XCTAssertEqual(request(permission), denied, "request() of \(permission)")
    }
  }

  func testPermanentlyDeniedWhileLocationServicesAreOn() {
    stubCoreLocation(status: .denied, servicesEnabled: true)

    for permission in locationPermissions {
      XCTAssertEqual(checkStatus(permission), permanentlyDenied, "status of \(permission)")
      XCTAssertEqual(request(permission), permanentlyDenied, "request() of \(permission)")
    }
  }

  func testPermanentlyDeniedAfterTheUserDeclinesTheDialog() {
    stubCoreLocation(status: .notDetermined, servicesEnabled: true, dialogAnswer: .denied)

    for permission in dialogPermissions {
      XCTAssertEqual(request(permission), permanentlyDenied, "request() of \(permission)")
    }
  }

  func testDeniedWhenLocationServicesTurnOffDuringTheDialog() {
    stubCoreLocation(status: .notDetermined, servicesEnabled: false, dialogAnswer: .denied)

    for permission in dialogPermissions {
      XCTAssertEqual(request(permission), denied, "request() of \(permission)")
    }
  }

  private func checkStatus(_ permission: Int) -> Int? {
    return call("checkPermissionStatus", arguments: permission) as? Int
  }

  private func request(_ permission: Int) -> Int? {
    return (call("requestPermissions", arguments: [permission]) as? [Int: Int])?[permission]
  }

  private func call(_ method: String, arguments: Any) -> Any? {
    let plugin = PermissionHandlerPlugin()
    // `PermissionManager` is not part of the public headers.
    let managerClass = NSClassFromString("PermissionManager") as! NSObject.Type
    plugin.setValue(managerClass.init(), forKey: "permissionManager")

    let answered = expectation(description: method)
    var answer: Any?
    plugin.handle(FlutterMethodCall(methodName: method, arguments: arguments)) { result in
      XCTAssertTrue(Thread.isMainThread, "the result must be delivered on the main thread")
      answer = result
      answered.fulfill()
    }
    wait(for: [answered], timeout: 10)
    return answer
  }

  private func stubCoreLocation(
    status: CLAuthorizationStatus, servicesEnabled: Bool, dialogAnswer: CLAuthorizationStatus? = nil
  ) {
    let requestWhenInUse: @convention(block) (CLLocationManager) -> Void = { manager in
      guard let dialogAnswer = dialogAnswer else {
        return XCTFail("the system request must not be made")
      }
      manager.delegate?.locationManager?(manager, didChangeAuthorization: dialogAnswer)
    }
    let authorizationStatus: @convention(block) (AnyObject) -> Int32 = { _ in status.rawValue }
    let locationServicesEnabled: @convention(block) (AnyObject) -> Bool = { _ in
      XCTAssertFalse(Thread.isMainThread, "locationServicesEnabled can block the main thread")
      return servicesEnabled
    }
    replace(
      class_getClassMethod(CLLocationManager.self, NSSelectorFromString("authorizationStatus"))!,
      with: authorizationStatus)
    replace(
      class_getClassMethod(CLLocationManager.self, NSSelectorFromString("locationServicesEnabled"))!,
      with: locationServicesEnabled)
    replace(
      class_getInstanceMethod(
        CLLocationManager.self, #selector(CLLocationManager.requestWhenInUseAuthorization))!,
      with: requestWhenInUse)
  }

  private func replace(_ method: Method, with block: Any) {
    let original = method_setImplementation(method, imp_implementationWithBlock(block))
    restoreCoreLocation.append { method_setImplementation(method, original) }
  }
}
