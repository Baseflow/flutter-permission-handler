import Cocoa
import FlutterMacOS
import XCTest
import permission_handler_apple

/// Calls the macOS plugin the way the Flutter engine does: on the main thread,
/// through `handle(_:result:)`.
///
/// Integers are the channel encoding from permission_handler_platform_interface
/// (`permissions.dart`) and `PermissionHandlerEnums.h`.
final class PermissionHandlerPluginTests: XCTestCase {
  private enum PermissionCode {
    static let location = 3
    static let locationAlways = 4
    static let locationWhenInUse = 5
    static let mediaLibrary = 6
    static let phone = 8
    static let sensors = 12
    static let notification = 17
    static let assistant = 38
  }

  private enum Status {
    static let denied = 0
    static let permanentlyDenied = 4
  }

  private enum Service {
    static let notApplicable = 2
  }

  private var plugin: PermissionHandlerPlugin!

  override func setUpWithError() throws {
    let viewController = try XCTUnwrap(
      NSApp.windows.lazy.compactMap { $0.contentViewController as? FlutterViewController }.first,
      "the test host should show the example's FlutterViewController")
    let registrar = CapturingRegistrar(
      wrapping: viewController.registrar(forPlugin: "PermissionHandlerPluginTests"))
    PermissionHandlerPlugin.register(with: registrar)
    plugin = try XCTUnwrap(registrar.delegate as? PermissionHandlerPlugin)
  }

  private func call(_ method: String, _ arguments: Any?) -> Any? {
    XCTAssertTrue(Thread.isMainThread)
    let answered = expectation(description: method)
    var value: Any?
    plugin.handle(FlutterMethodCall(methodName: method, arguments: arguments)) { result in
      XCTAssertTrue(Thread.isMainThread, "\(method) must answer on the main thread")
      value = result
      answered.fulfill()
    }
    wait(for: [answered], timeout: 10)
    return value
  }

  /// The notification status comes from a completion handler; waiting for it
  /// on the main thread would freeze the app.
  func testNotificationStatusDoesNotWaitOnTheMainThread() {
    let answered = expectation(description: "notification permission status")
    var handleReturned = false

    plugin.handle(
      FlutterMethodCall(methodName: "checkPermissionStatus", arguments: PermissionCode.notification)
    ) { result in
      XCTAssertTrue(handleReturned, "the main thread waited for the status")
      XCTAssertTrue(Thread.isMainThread)
      XCTAssertNotNil(result as? Int)
      answered.fulfill()
    }
    handleReturned = true

    wait(for: [answered], timeout: 10)
  }

  /// A Mac cannot place calls. The check must not open a `tel://` URL, which
  /// launched FaceTime in an earlier version.
  func testPhoneServiceIsNotApplicable() {
    XCTAssertEqual(
      call("checkServiceStatus", PermissionCode.phone) as? Int, Service.notApplicable)
  }

  func testUnavailablePermissionsAreDenied() {
    for permission in [
      PermissionCode.mediaLibrary, PermissionCode.phone, PermissionCode.sensors,
      PermissionCode.assistant,
    ] {
      XCTAssertEqual(
        call("checkPermissionStatus", permission) as? Int, Status.denied,
        "permission \(permission)")
    }
  }

  func testRequestingUnavailablePermissionsResolvesWithoutAPrompt() {
    let permissions = [
      PermissionCode.mediaLibrary, PermissionCode.phone, PermissionCode.sensors,
      PermissionCode.assistant,
    ]
    let result = call("requestPermissions", permissions) as? [Int: Int]

    XCTAssertEqual(result?.count, permissions.count)
    for permission in permissions {
      XCTAssertEqual(result?[permission], Status.permanentlyDenied, "permission \(permission)")
    }
  }

  /// macOS has a single "authorized" location state.
  func testLocationPermissionsShareOneStatus() {
    let statuses = [
      PermissionCode.location, PermissionCode.locationAlways, PermissionCode.locationWhenInUse,
    ].map { call("checkPermissionStatus", $0) as? Int }

    XCTAssertNotNil(statuses[0])
    XCTAssertEqual(Set(statuses).count, 1, "\(statuses)")
  }
}

/// Forwards to the app's registrar and keeps the plugin instance that
/// `register(with:)` creates, so tests can call it directly.
private final class CapturingRegistrar: NSObject, FlutterPluginRegistrar {
  private let wrapped: FlutterPluginRegistrar
  private(set) var delegate: FlutterPlugin?

  init(wrapping registrar: FlutterPluginRegistrar) {
    wrapped = registrar
  }

  var messenger: FlutterBinaryMessenger { wrapped.messenger }
  var textures: FlutterTextureRegistry { wrapped.textures }
  var view: NSView? { wrapped.view }
  var viewController: NSViewController? { wrapped.viewController }

  func addMethodCallDelegate(_ delegate: FlutterPlugin, channel: FlutterMethodChannel) {
    self.delegate = delegate
  }

  func addApplicationDelegate(_ delegate: FlutterAppLifecycleDelegate) {
    wrapped.addApplicationDelegate(delegate)
  }

  func register(_ factory: FlutterPlatformViewFactory, withId factoryId: String) {
    wrapped.register(factory, withId: factoryId)
  }

  func publish(_ value: NSObject) {
    wrapped.publish(value)
  }

  func lookupKey(forAsset asset: String) -> String {
    wrapped.lookupKey(forAsset: asset)
  }

  func lookupKey(forAsset asset: String, fromPackage package: String) -> String {
    wrapped.lookupKey(forAsset: asset, fromPackage: package)
  }
}
