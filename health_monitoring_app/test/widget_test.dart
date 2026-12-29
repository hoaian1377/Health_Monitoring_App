import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_monitoring_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Đăng nhập yêu cầu tên đăng nhập và mật khẩu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HealthApp());
    await tester.pumpAndSettle();

    final login = find.widgetWithText(ElevatedButton, 'Đăng nhập');
    await tester.ensureVisible(login);
    await tester.tap(login);
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập tên đăng nhập'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });
}
