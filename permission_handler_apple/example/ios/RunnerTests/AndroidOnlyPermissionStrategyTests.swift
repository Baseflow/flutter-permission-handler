import Flutter
import XCTest
import permission_handler_apple

/// The integers below are the values of `Permission`, `PermissionStatus` and `ServiceStatus`, as
/// encoded by permission_handler_platform_interface.
final class AndroidOnlyPermissionStrategyTests: XCTestCase {
  private let denied = 0
  private let granted = 1
  private let permanentlyDenied = 4
  private let serviceDisabled = 0

  private let androidOnly = [
    13,  // sms
    16,  // ignoreBatteryOptimizations
    18,  // accessMediaLocation
    22,  // manageExternalStorage
    23,  // systemAlertWindow
    24,  // requestInstallPackages
    27,  // accessNotificationPolicy
    28,  // bluetoothScan
    29,  // bluetoothAdvertise
    30,  // bluetoothConnect
    33,  // audio
    34,  // scheduleExactAlarm
  ]

  private let unsupported = [
    19,  // activityRecognition
    20,  // unknown
    31,  // nearbyWifiDevices
    32,  // videos
    35,  // sensorsAlways
    40,  // accessLocalNetwork
  ]

  // The example's debug flavor declares no usage description for these, so their macros are off.
  private let disabledByMacro = [
    2,  // contacts
    38,  // assistant
  ]

  func testAndroidOnlyPermissionsAreGranted() {
    for permission in androidOnly {
      XCTAssertEqual(status(of: permission), granted, "status of \(permission)")
      XCTAssertEqual(request(permission), granted, "request of \(permission)")
      XCTAssertEqual(serviceStatus(of: permission), serviceDisabled, "service status of \(permission)")
    }
  }

  // Kept apart from `androidOnly`: the service status of phone depends on the device.
  func testPhoneIsGranted() {
    let phone = 8
    XCTAssertEqual(status(of: phone), granted)
    XCTAssertEqual(request(phone), granted)
  }

  func testUnsupportedPermissionsAreNotGranted() {
    for permission in unsupported {
      XCTAssertEqual(status(of: permission), denied, "status of \(permission)")
      XCTAssertEqual(request(permission), permanentlyDenied, "request of \(permission)")
    }
  }

  func testPermissionsDisabledByMacroAreNotGranted() {
    for permission in disabledByMacro {
      XCTAssertEqual(status(of: permission), denied, "status of \(permission)")
      XCTAssertEqual(request(permission), permanentlyDenied, "request of \(permission)")
    }
  }

  private func status(of permission: Int) -> Int? {
    call("checkPermissionStatus", permission) as? Int
  }

  private func serviceStatus(of permission: Int) -> Int? {
    call("checkServiceStatus", permission) as? Int
  }

  private func request(_ permission: Int) -> Int? {
    (call("requestPermissions", [permission]) as? [Int: Int])?[permission]
  }

  private func call(_ method: String, _ arguments: Any) -> Any? {
    let plugin = PermissionHandlerPlugin()
    // PermissionManager is not a public header, so Swift cannot call initWithPermissionManager.
    let manager = (NSClassFromString("PermissionManager") as! NSObject.Type).init()
    plugin.setValue(manager, forKey: "permissionManager")

    var answer: Any?
    plugin.handle(FlutterMethodCall(methodName: method, arguments: arguments)) { answer = $0 }
    return answer
  }
}
