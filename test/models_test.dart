import 'package:flutter_test/flutter_test.dart';
import 'package:homeserve_uzbekistan/models/app_user.dart';
import 'package:homeserve_uzbekistan/models/chat_message.dart';
import 'package:homeserve_uzbekistan/models/external_data.dart';
import 'package:homeserve_uzbekistan/models/service_order.dart';
import 'package:homeserve_uzbekistan/models/service_provider.dart';

void main() {
  group('Core Dart Data Models', () {
    test('AppUser serializes to and from Map', () {
      const user = AppUser(
        id: 'u1',
        fullName: 'Dilnoza Karimova',
        phone: '+998 90 123 45 67',
        district: 'Yunusobod',
        isBusiness: false,
      );
      final restored = AppUser.fromMap(user.toMap());
      expect(restored.id, 'u1');
      expect(restored.fullName, 'Dilnoza Karimova');
      expect(restored.district, 'Yunusobod');
      expect(restored.isBusiness, isFalse);
    });

    test('ServiceProvider encodes services list and toggles online status', () {
      const prov = ServiceProvider(
        id: 'p1',
        brandName: 'Toshkent Usta Pro',
        description: 'Fast electrical repairs',
        services: ['Electricity Repair', 'Appliance Repair'],
        totalProfit: 500000,
      );
      final restored = ServiceProvider.fromMap(prov.toMap());
      expect(restored.services, ['Electricity Repair', 'Appliance Repair']);
      expect(restored.isOnline, isTrue);
      expect(restored.copyWith(isOnline: false).isOnline, isFalse);
    });

    test('ServiceOrder preserves status and price across serialization', () {
      final now = DateTime(2026, 12, 2, 10, 30);
      final order = ServiceOrder(
        id: 'o1',
        serviceType: 'Plumbing',
        clientName: 'Sardorbek',
        district: 'Chilonzor',
        price: 185000,
        status: 'Active',
        createdAt: now,
      );
      final restored = ServiceOrder.fromMap(order.toMap());
      expect(restored.price, 185000);
      expect(restored.status, 'Active');
      expect(restored.createdAt, now);
    });

    test('ChatMessage serializes boolean isProvider correctly', () {
      final msg = ChatMessage(
        id: 'm1',
        orderId: 'o1',
        senderName: 'Usta',
        isProvider: true,
        text: 'On my way',
        timestamp: DateTime(2026, 12, 2),
      );
      final restored = ChatMessage.fromMap(msg.toMap());
      expect(restored.isProvider, isTrue);
      expect(restored.text, 'On my way');
    });

    test('CurrencyRate parses CBU.uz JSON format', () {
      final rate = CurrencyRate.fromCbuJson({
        'Ccy': 'USD',
        'CcyNm_EN': 'US Dollar',
        'Rate': '12850.50',
        'Diff': '12.30',
        'Date': '02.12.2026',
      });
      expect(rate.code, 'USD');
      expect(rate.rateUzs, 12850.50);
      expect(rate.diff, 12.30);
    });
  });
}
