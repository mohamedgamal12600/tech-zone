// orders_screen_test.dart
// Regression: opening My orders must not notify listeners while the tree is
// still building.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:teachzone/core/services/auth_service.dart';
import 'package:teachzone/core/state/auth_model.dart';
import 'package:teachzone/core/state/orders_model.dart';
import 'package:teachzone/screens/orders/orders_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('My orders opens without a build-phase exception', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.signOut();
    await AuthService.instance.init();
    await AuthService.instance.createUserWithEmailAndPassword(
      'orders@techzone.dev',
      'secret123',
      'Orders Tester',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthModel()),
          ChangeNotifierProvider(create: (_) => OrdersModel()),
        ],
        child: const MaterialApp(home: OrdersScreen()),
      ),
    );

    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(tester.takeException(), isNull);
    expect(find.byType(OrdersScreen), findsOneWidget);
  });
}
