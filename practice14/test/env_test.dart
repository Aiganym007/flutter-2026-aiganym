import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:users/core/env.dart';
import 'package:users/features/settings/about_screen.dart';

void main() {
  test('Env defaults when no --dart-define is given', () {
    expect(Env.host, 'jsonplaceholder.typicode.com');
    expect(Env.name, 'local');
    expect(Env.useFakes, isFalse);
  });

  testWidgets('AboutScreen shows version, build number, mode, env, host',
      (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'Users',
      packageName: 'kz.aiganym.users',
      version: '1.0.1',
      buildNumber: '2',
      buildSignature: '',
    );
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Version 1.0.1 (2)'), findsOneWidget);
    expect(find.text('debug'), findsOneWidget);
    expect(find.text('local'), findsOneWidget);
    expect(find.text('jsonplaceholder.typicode.com'), findsOneWidget);
  });
}