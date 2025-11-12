import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Since FinancialItem is abstract, we create a simple concrete class
// for testing purposes. It just needs to satisfy the abstract requirements.
class _ConcreteFinancialItem extends FinancialItem {
  _ConcreteFinancialItem({
    super.id,
    required super.name,
    required super.icon,
    required super.amount,
    super.createdAt,
  });

  // This is required by the abstract class, but for this test,
  // we can just have it return an empty map.
  @override
  Map<String, dynamic> toJson() => {};
}

void main() {
  group('FinancialItem Abstract Class', () {
    test(
        'constructor should generate a new id and createdAt timestamp if none are provided',
            () {
          // 1. ARRANGE & ACT: Create an instance with only the required fields.
          final item = _ConcreteFinancialItem(
            name: 'Test Item',
            icon: Icons.question_mark,
            amount: 100.0,
          );

          // 2. ASSERT:
          // The 'id' should be a non-empty string (a UUID).
          expect(item.id, isA<String>());
          expect(item.id, isNotEmpty);

          // The 'createdAt' should be a recent timestamp.
          // We check that it's very close to the current time.
          expect(
            item.createdAt.isAfter(DateTime.now().subtract(const Duration(seconds: 2))),
            isTrue,
          );
        });

    test(
        'constructor should use the provided id and createdAt timestamp when they are given',
            () {
          // 1. ARRANGE: Define a specific ID and timestamp.
          const specificId = 'my-custom-id-123';
          final specificDate = DateTime(2023, 5, 20);

          // 2. ACT: Create an instance, passing in the specific values.
          final item = _ConcreteFinancialItem(
            id: specificId,
            name: 'Provided Item',
            icon: Icons.check_circle,
            amount: 50.0,
            createdAt: specificDate,
          );

          // 3. ASSERT:
          // The properties should match exactly what we provided.
          expect(item.id, equals(specificId));
          expect(item.createdAt, equals(specificDate));
        });

    test('constructor should correctly assign all properties', () {
      // ARRANGE & ACT: Create a standard item.
      final item = _ConcreteFinancialItem(
        name: 'Full Item',
        icon: Icons.star,
        amount: 99.99,
      );

      // ASSERT: Ensure the basic properties were assigned correctly.
      expect(item.name, 'Full Item');
      expect(item.icon, Icons.star);
      expect(item.amount, 99.99);
    });
  });
}
