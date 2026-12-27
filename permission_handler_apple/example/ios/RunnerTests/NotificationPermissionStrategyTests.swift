import Flutter
import UserNotifications
import XCTest
import permission_handler_apple

/// The notification status is delivered by
/// `-[UNUserNotificationCenter getNotificationSettingsWithCompletionHandler:]`.
/// Method calls arrive on the main thread; waiting there for that completion
/// handler blocks the UI, and when the handler is scheduled on the main queue
/// (seen on iOS 27) the wait never ends. These tests call the plugin the way
/// the Flutter engine does — on the main thread.
final class NotificationPermissionStrategyTests: XCTestCase {
  // `Permission.notification`, as encoded by permission_handler_platform_interface.
  private let notification = 17

  // `PermissionStatus.denied`, see PermissionHandlerEnums.h.
  private let denied = 0

  func testCheckNotificationStatusDoesNotWaitOnTheMainThread() {
    XCTAssertTrue(Thread.isMainThread)
    // The status check goes through `+[PermissionManager checkPermissionStatus:result:]`,
    // which needs no manager instance.
    let plugin = PermissionHandlerPlugin()
    let answered = expectation(description: "notification permission status")
    var handleReturned = false

    plugin.handle(FlutterMethodCall(methodName: "checkPermissionStatus", arguments: notification)) { result in
      XCTAssertTrue(
        handleReturned,
        "the status was resolved before handleMethodCall returned, i.e. the main thread waited for it")
      XCTAssertTrue(Thread.isMainThread, "the result must be delivered on the main thread")
      // A fresh install has not been asked yet: notDetermined is reported as
      // `denied`, as before.
      XCTAssertEqual(result as? Int, self.denied)
      answered.fulfill()
    }
    handleReturned = true

    wait(for: [answered], timeout: 10)
  }
}

/// Replaces what iOS reports, because nobody can answer the system dialog in a test.
final class NotificationRequestTests: XCTestCase {
  // As encoded by permission_handler_platform_interface.
  private let notification: Int32 = 17
  private let criticalAlerts: Int32 = 26

  // See PermissionHandlerEnums.h.
  private let denied: Int32 = 0
  private let granted: Int32 = 1
  private let permanentlyDenied: Int32 = 4
  private let provisional: Int32 = 5

  private typealias Settings = (authorization: UNAuthorizationStatus, critical: UNNotificationSetting)

  private var settings: Settings = (.notDetermined, .notSupported)
  private var systemRequests = 0
  private var events: [String] = []
  private var restore: [() -> Void] = []

  override func tearDown() {
    restore.reversed().forEach { $0() }
    restore = []
    super.tearDown()
  }

  func testCriticalAlertsDeniedAfterNotificationsWereAllowed() throws {
    try check(
      criticalAlerts, from: (.authorized, .notSupported), to: (.authorized, .disabled), granted: true,
      expected: permanentlyDenied)
  }

  func testNotificationsDeniedAfterCriticalAlertsWereAllowed() throws {
    try check(
      notification, from: (.notDetermined, .enabled), to: (.denied, .enabled), granted: true,
      expected: permanentlyDenied)
  }

  func testCriticalAlertsReportTheSetting() throws {
    let nothing: Settings = (.notDetermined, .notSupported)
    try check(criticalAlerts, from: nothing, to: (.notDetermined, .enabled), granted: true, expected: granted)
    try check(criticalAlerts, from: nothing, to: (.notDetermined, .disabled), granted: false, expected: permanentlyDenied)
    // Without the entitlement iOS shows no dialog and leaves the setting at `notSupported`.
    try check(criticalAlerts, from: nothing, to: nothing, granted: false, expected: denied)
    try check(
      criticalAlerts, from: (.authorized, .notSupported), to: (.authorized, .notSupported), granted: true,
      expected: denied)
    try check(criticalAlerts, from: nothing, to: nothing, granted: false, failing: true, expected: denied)
    try check(
      criticalAlerts, from: nothing, to: (.notDetermined, .enabled), granted: true, failing: true, expected: granted)
  }

  func testNotificationsReportTheSetting() throws {
    let nothing: Settings = (.notDetermined, .notSupported)
    let trial: Settings = (.provisional, .notSupported)
    try check(notification, from: nothing, to: (.authorized, .notSupported), granted: true, expected: granted)
    try check(notification, from: nothing, to: (.denied, .notSupported), granted: false, expected: permanentlyDenied)
    try check(notification, from: trial, to: (.authorized, .notSupported), granted: true, expected: granted)
    try check(notification, from: trial, to: (.denied, .notSupported), granted: false, expected: permanentlyDenied)
    try check(notification, from: trial, to: trial, granted: true, expected: provisional)
    try check(notification, from: trial, to: trial, granted: false, expected: provisional)
    try check(notification, from: nothing, to: nothing, granted: false, expected: denied)
    try check(notification, from: nothing, to: nothing, granted: false, failing: true, expected: denied)
    try check(
      notification, from: nothing, to: (.authorized, .notSupported), granted: true, failing: true, expected: granted)
  }

  func testAnsweredCriticalAlertsAreNotRequestedAgain() throws {
    for (setting, expected) in [(UNNotificationSetting.disabled, permanentlyDenied), (.enabled, granted)] {
      let answered: Settings = (.notDetermined, setting)
      try check(criticalAlerts, from: answered, to: answered, granted: true, asks: false, expected: expected)
    }
  }

  func testAnsweredNotificationsAreNotRequestedAgain() throws {
    for (status, expected) in [
      (UNAuthorizationStatus.denied, permanentlyDenied), (.authorized, granted), (.ephemeral, granted),
    ] {
      let answered: Settings = (status, .notSupported)
      try check(notification, from: answered, to: answered, granted: true, asks: false, expected: expected)
    }
  }

  private func check(
    _ permission: Int32, from before: Settings, to after: Settings, granted: Bool, failing: Bool = false,
    asks: Bool = true, expected: Int32, line: UInt = #line
  ) throws {
    let name = permission == criticalAlerts ? "CriticalAlertsPermissionStrategy" : "NotificationPermissionStrategy"
    let strategyClass = NSClassFromString(name) as! NSObject.Type
    // A disabled strategy always reports `permanentlyDenied`, which would look like a pass.
    try XCTSkipIf(
      strategyClass.superclass() == NSClassFromString("UnknownPermissionStrategy"),
      "\(name) is compiled out: build with PERMISSION_CRITICAL_ALERTS=1 and PERMISSION_NOTIFICATIONS=1")

    stubSystem(answer: after, granted: granted, error: failing ? NSError(domain: UNErrorDomain, code: 1) : nil)
    defer {
      restore.reversed().forEach { $0() }
      restore = []
    }
    settings = before
    systemRequests = 0
    events = []

    let answered = expectation(description: "request")
    request(strategyClass.init(), permission) { status in
      XCTAssertTrue(Thread.isMainThread, "the result must be delivered on the main thread", line: line)
      self.events.append("result \(status)")
      answered.fulfill()
    }
    wait(for: [answered], timeout: 10)
    // Reading the status also gives a second completion the time to show up in `events`.
    let status = readStatus(permission)

    let registers = asks && granted && !failing
    XCTAssertEqual(events, (registers ? ["register"] : []) + ["result \(expected)"], line: line)
    XCTAssertEqual(status, Int(expected), "status after the request", line: line)
    XCTAssertEqual(systemRequests, asks ? 1 : 0, "system requests", line: line)
  }

  /// `PermissionStrategy` is not part of the public headers, so Swift can only call it by selector.
  private func request(_ strategy: NSObject, _ permission: Int32, completion: @escaping (Int32) -> Void) {
    typealias Request = @convention(c) (
      AnyObject, Selector, Int32, @escaping @convention(block) (Int32) -> Void,
      @escaping @convention(block) (NSString, NSString) -> Void
    ) -> Void
    let selector = NSSelectorFromString("requestPermission:completionHandler:errorHandler:")
    let implementation = unsafeBitCast(strategy.method(for: selector), to: Request.self)
    implementation(strategy, selector, permission, completion, { code, _ in XCTFail("error: \(code)") })
  }

  private func readStatus(_ permission: Int32) -> Int? {
    let answered = expectation(description: "status")
    var status: Int?
    PermissionHandlerPlugin().handle(
      FlutterMethodCall(methodName: "checkPermissionStatus", arguments: Int(permission))
    ) { result in
      status = result as? Int
      answered.fulfill()
    }
    wait(for: [answered], timeout: 10)
    return status
  }

  private func stubSystem(answer: Settings, granted: Bool, error: NSError?) {
    typealias AskHandler = @convention(block) (Bool, NSError?) -> Void
    let ask: @convention(block) (AnyObject, UInt, @escaping AskHandler) -> Void = { _, _, handler in
      self.systemRequests += 1
      DispatchQueue.global().async {
        self.settings = answer
        handler(granted, error)
      }
    }
    replace(UNUserNotificationCenter.self, "requestAuthorizationWithOptions:completionHandler:", with: ask)

    typealias SettingsHandler = @convention(block) (UNNotificationSettings) -> Void
    typealias GetSettings = @convention(c) (AnyObject, Selector, @escaping SettingsHandler) -> Void
    let selector = NSSelectorFromString("getNotificationSettingsWithCompletionHandler:")
    let original = unsafeBitCast(
      class_getMethodImplementation(UNUserNotificationCenter.self, selector)!, to: GetSettings.self)
    let getSettings: @convention(block) (AnyObject, @escaping SettingsHandler) -> Void = { center, handler in
      original(center, selector) { settings in
        DispatchQueue.global().async { handler(settings) }
      }
    }
    replace(UNUserNotificationCenter.self, "getNotificationSettingsWithCompletionHandler:", with: getSettings)

    let authorization: @convention(block) (AnyObject) -> Int = { _ in self.settings.authorization.rawValue }
    let critical: @convention(block) (AnyObject) -> Int = { _ in self.settings.critical.rawValue }
    replace(UNNotificationSettings.self, "authorizationStatus", with: authorization)
    replace(UNNotificationSettings.self, "criticalAlertSetting", with: critical)

    let register: @convention(block) (AnyObject) -> Void = { _ in
      XCTAssertTrue(Thread.isMainThread, "registerForRemoteNotifications needs the main thread")
      self.events.append("register")
    }
    replace(UIApplication.self, "registerForRemoteNotifications", with: register)
  }

  private func replace(_ owner: AnyClass, _ selector: String, with block: Any) {
    let method = class_getInstanceMethod(owner, NSSelectorFromString(selector))!
    let original = method_setImplementation(method, imp_implementationWithBlock(block))
    restore.append { method_setImplementation(method, original) }
  }
}
