@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler_html/web_delegate.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

void main() {
  group('requestPermissions for Permission.notification', () {
    final notification = globalContext['Notification'];

    tearDown(() => globalContext['Notification'] = notification);

    Future<PermissionStatus?> requestWithResult(String result) async {
      globalContext['Notification'] = JSObject()
        ..['requestPermission'] = (() => Future.value(result.toJS).toJS).toJS;

      final statuses = await WebDelegate(
        null,
        null,
        null,
      ).requestPermissions([Permission.notification]);
      return statuses[Permission.notification];
    }

    test('returns granted when the user allows notifications', () async {
      expect(await requestWithResult('granted'), PermissionStatus.granted);
    });

    test(
      'returns permanentlyDenied when the user blocks notifications',
      () async {
        expect(
          await requestWithResult('denied'),
          PermissionStatus.permanentlyDenied,
        );
      },
    );

    test('returns denied when the user dismisses the prompt', () async {
      expect(await requestWithResult('default'), PermissionStatus.denied);
    });

    test(
      'returns permanentlyDenied when the Notification API is unavailable',
      () async {
        // Safari on iOS only exposes the Notification API to Home Screen web
        // apps, so a page opened in a browser tab has no `Notification`.
        globalContext.delete('Notification'.toJS);

        final statuses = await WebDelegate(
          null,
          null,
          null,
        ).requestPermissions([Permission.notification]);

        expect(statuses, {
          Permission.notification: PermissionStatus.permanentlyDenied,
        });
      },
    );
  });
}
