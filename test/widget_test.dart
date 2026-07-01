import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stvt_user_management/main.dart';
import 'package:stvt_user_management/providers/user_provider.dart';

void main() {
  testWidgets('User Management Screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame, wrapped in MultiProvider
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
        ],
        child: const MyApp(),
      ),
    );

    // Initial load will trigger fetching (600ms delay). Settle all timers.
    await tester.pumpAndSettle(const Duration(milliseconds: 1000));

    // Verify main header title
    expect(find.text('QUẢN LÝ THÀNH VIÊN'), findsOneWidget);

    // Verify dashboard cards are initialized
    expect(find.text('Tổng cộng'), findsOneWidget);
    expect(find.text('Đang hoạt động'), findsOneWidget);
    expect(find.text('Bị vô hiệu hóa'), findsOneWidget);

    // Verify search bar input field exists
    expect(find.byType(TextField), findsOneWidget);
  });
}
