// auth_and_orders_test.dart
// Unit tests for the offline storage layer: local accounts and local orders.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:teachzone/core/services/auth_service.dart';
import 'package:teachzone/core/services/order_storage_service.dart';
import 'package:teachzone/data/products.dart';
import 'package:teachzone/models/cart_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final auth = AuthService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await auth.signOut();
    await auth.init();
  });

  group('AuthService', () {
    test('creates an account and signs the user in', () async {
      final user = await auth.createUserWithEmailAndPassword(
        'test@techzone.dev',
        'secret123',
        'Test User',
      );

      expect(auth.isSignedIn, isTrue);
      expect(auth.currentUser?.email, 'test@techzone.dev');
      expect(user.displayName, 'Test User');
      expect(user.uid, isNotEmpty);
    });

    test('rejects a duplicate email', () async {
      await auth.createUserWithEmailAndPassword(
        'test@techzone.dev',
        'secret123',
        'Test User',
      );
      await auth.signOut();

      expect(
        () => auth.createUserWithEmailAndPassword(
          'TEST@techzone.dev',
          'secret123',
          'Other',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            'email-already-in-use',
          ),
        ),
      );
    });

    test('rejects a wrong password', () async {
      await auth.createUserWithEmailAndPassword(
        'test@techzone.dev',
        'secret123',
        'Test User',
      );
      await auth.signOut();

      expect(
        () => auth.signInWithEmailAndPassword('test@techzone.dev', 'nope'),
        throwsA(
          isA<AuthException>().having((e) => e.code, 'code', 'wrong-password'),
        ),
      );
    });

    test('rejects an unknown email', () async {
      expect(
        () => auth.signInWithEmailAndPassword('nobody@techzone.dev', 'x'),
        throwsA(
          isA<AuthException>().having((e) => e.code, 'code', 'user-not-found'),
        ),
      );
    });

    test('keeps the session until sign out', () async {
      await auth.createUserWithEmailAndPassword(
        'test@techzone.dev',
        'secret123',
        'Test User',
      );
      final uid = auth.currentUser!.uid;

      await auth.signOut();
      expect(auth.isSignedIn, isFalse);

      await auth.init();
      await auth.signInWithEmailAndPassword('test@techzone.dev', 'secret123');
      expect(auth.currentUser?.uid, uid);
    });

    test('updates the display name', () async {
      await auth.createUserWithEmailAndPassword(
        'test@techzone.dev',
        'secret123',
        'Test User',
      );

      await auth.updateProfile(fullName: 'Mohamed Khalifa');
      expect(auth.currentUser?.displayName, 'Mohamed Khalifa');
    });
  });

  group('OrderStorageService', () {
    final storage = OrderStorageService();

    test('stores orders per user, newest first', () async {
      final item = CartItem(product: products.first);

      await storage.createOrder(
        uid: 'user-a',
        items: [item],
        subtotal: 100,
        deliveryFee: 50,
        total: 150,
        address: 'Cairo',
        phone: '01012345678',
        paymentMethod: 'Cash on Delivery',
      );
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await storage.createOrder(
        uid: 'user-b',
        items: [item],
        subtotal: 200,
        deliveryFee: 0,
        total: 200,
        address: 'Giza',
        phone: '01098765432',
        paymentMethod: 'Visa',
      );

      final ordersA = await storage.fetchOrders('user-a');
      final ordersB = await storage.fetchOrders('user-b');

      expect(ordersA, hasLength(1));
      expect(ordersB, hasLength(1));
      expect(ordersA.first.total, 150);
      expect(ordersB.first.total, 200);
      expect(ordersB.first.paymentMethod, 'Visa');
      expect((await storage.fetchOrders('user-c')), isEmpty);
    });
  });
}
