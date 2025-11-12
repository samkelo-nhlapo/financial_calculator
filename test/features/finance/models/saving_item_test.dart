import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
// Import the SavingItem class, which also brings in the SavingType enum.
import 'package:financial_calculator/features/finance/models/saving_item.dart';

void main() {
  group('SavingItem Model', () {
    // This test verifies the core serialization and deserialization logic.
    test('should correctly perform toJson and fromJson round-trip', () {
      // 1. ARRANGE: Create an instance of the model with all properties set.
      final originalItem = SavingItem(
        id: 'test_saving_id_456',
        name: 'Vacation Fund',
        icon: Icons.beach_access,
        monthlyContribution: 250.0,
        type: SavingType.goalBased,
        totalAmount: 3000.0,
        targetDate: DateTime(2026, 6, 15),
        createdAt: DateTime(2024, 1, 1),
      );

      // 2. ACT: Convert the model to JSON, then immediately back to a model.
      final json = originalItem.toJson();
      final newItem = SavingItem.fromJson(json);

      // 3. ASSERT: Check that every single property of the new model
      // matches the original model.
      expect(newItem.id, originalItem.id);
      expect(newItem.name, originalItem.name);
      expect(newItem.monthlyContribution, originalItem.monthlyContribution);
      expect(newItem.type, originalItem.type);
      expect(newItem.totalAmount, originalItem.totalAmount);
      expect(newItem.targetDate, originalItem.targetDate);
      expect(newItem.createdAt, originalItem.createdAt);
      // For IconData, we compare the codePoint.
      expect(newItem.icon.codePoint, originalItem.icon.codePoint);
    });

    test('copyWith should create a copy with updated values', () {
      // ARRANGE: Create an original item.
      final originalItem = SavingItem(
        name: 'Emergency Fund',
        monthlyContribution: 100,
        icon: Icons.emergency,
        type: SavingType.general,
      );

      // ACT: Use copyWith to create new versions with different properties.
      final updatedItem = originalItem.copyWith(totalAmount: 500.0);
      final renamedItem = originalItem.copyWith(name: 'Main Emergency Fund');

      // ASSERT:
      // Check the updated item
      expect(updatedItem.totalAmount, 500.0);
      expect(updatedItem.name, originalItem.name); // Name should be unchanged
      expect(updatedItem.id, originalItem.id);

      // Check the renamed item
      expect(renamedItem.name, 'Main Emergency Fund');
      expect(renamedItem.totalAmount, originalItem.totalAmount); // Amount should be unchanged
    });

    test('getters should return correct values', () {
      // ARRANGE: Create items to test the getter logic.
      final goalItem = SavingItem(
        name: 'New Car',
        icon: Icons.directions_car,
        monthlyContribution: 500,
        type: SavingType.goalBased,
        totalAmount: 12000,
        targetDate: DateTime(2026, 12, 1),
      );

      final generalItem = SavingItem(
        name: 'General Savings',
        icon: Icons.savings,
        monthlyContribution: 50,
        type: SavingType.general,
      );

      // ACT & ASSERT for timeToGoal
      expect(goalItem.timeToGoal, '2 years to reach goal');
      expect(generalItem.timeToGoal, ''); // Should be empty for general type

      // ACT & ASSERT for targetDateFormatted
      // Note: The format depends on the default locale for testing. 'December 2026' is standard.
      expect(goalItem.targetDateFormatted, 'Goal: December 2026');
      expect(generalItem.targetDateFormatted, ''); // Should be empty for general type
    });
  });
}
