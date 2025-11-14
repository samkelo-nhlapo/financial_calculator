import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _ConcreteFinancialItem extends FinancialItem {
  _ConcreteFinancialItem({
    super.id,
    required super.name,
    required super.icon,
    required super.amount,
    super.createdAt,
  });

  @override
  Map<String, dynamic> toJson() => {};
}

void main() {
  group('FinancialItem Abstract Class', () {
    test(
        'constructor should generate a new id and createdAt timestamp if none are provided',
        () {
      final item = _ConcreteFinancialItem(
        name: 'Test Item',
        icon: Icons.question_mark,
        amount: 100.0,
      );

      expect(item.id, isA<String>());
      expect(item.id, isNotEmpty);

      expect(
        item.createdAt.isAfter(DateTime.now().subtract(const Duration(seconds: 2))),
        isTrue,
      );
    });

    test(
        'constructor should use the provided id and createdAt timestamp when they are given',
        () {
      const specificId = 'my-custom-id-123';
      final specificDate = DateTime(2023, 5, 20);

      final item = _ConcreteFinancialItem(
        id: specificId,
        name: 'Provided Item',
        icon: Icons.check_circle,
        amount: 50.0,
        createdAt: specificDate,
      );

      expect(item.id, equals(specificId));
      expect(item.createdAt, equals(specificDate));
    });

    test('constructor should correctly assign all properties', () {
      final item = _ConcreteFinancialItem(
        name: 'Full Item',
        icon: Icons.star,
        amount: 99.99,
      );

      expect(item.name, 'Full Item');
      expect(item.icon, Icons.star);
      expect(item.amount, 99.99);
    });
  });
}
