import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:modern_divination_hub/app/app.dart';

void main() {
  testWidgets('renders sign in screen', (WidgetTester tester) async {
    await tester.pumpWidget(const DivinationHubApp());
    await tester.pumpAndSettle();

    expect(find.text('Fate Lab'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
  });

  testWidgets('navigates to home after tapping sign in',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DivinationHubApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('googleSignInButton')));
    await tester.pumpAndSettle();

    expect(find.text('ดูดวง Bazi'), findsOneWidget);
    expect(find.text('กระทู้ล่าสุด'), findsOneWidget);
    expect(find.text('หน้าแรก'), findsOneWidget);
    expect(find.text('โปรไฟล์'), findsOneWidget);
  });

  testWidgets('switches to profile tab from footer nav',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DivinationHubApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('googleSignInButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('โปรไฟล์'));
    await tester.pumpAndSettle();

    expect(find.text('โปรไฟล์'), findsWidgets);
    expect(find.text('ข้อมูลส่วนตัว'), findsOneWidget);
    expect(find.text('ออกจากระบบ'), findsOneWidget);
  });
}
