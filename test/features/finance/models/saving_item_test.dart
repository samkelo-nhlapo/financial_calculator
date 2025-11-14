import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';

void main() {
  group('SavingItem Model', () {
    test('should correctly perform toJson and fromJson round-trip', () {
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

      final json = originalItem.toJson();
      final newItem = SavingItem.fromJson(json);

      expect(newItem.id, originalItem.id);
      expect(newItem.name, originalItem.name);
      expect(newItem.monthlyContribution, originalItem.monthlyContribution);
      expect(newItem.type, originalItem.type);
      expect(newItem.totalAmount, originalItem.totalAmount);
      expect(newItem.targetDate, originalItem.targetDate);
      expect(newItem.createdAt, originalItem.createdAt);
      expect(newItem.icon.codePoint, originalItem.icon.codePoint);
    });

    test('copyWith should create a copy with updated values', () {
      final originalItem = SavingItem(
        name: 'Emergency Fund',
        monthlyContribution: 100,
        icon: Icons.emergency,
        type: SavingType.general,
      );

      final updatedItem = originalItem.copyWith(totalAmount: 500.0);
      final renamedItem = originalItem.copyWith(name: 'Main Emergency Fund');

      expect(updatedItem.totalAmount, 500.0);
      expect(updatedItem.name, originalItem.name);
      expect(updatedItem.id, originalItem.id);

      expect(renamedItem.name, 'Main Emergency Fund');
      expect(renamedItem.totalAmount, originalItem.totalAmount);
    });

    test('getters should return correct values', () {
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

      expect(goalItem.timeToGoal, '2 years to reach goal');
      expect(generalItem.timeToGoal, '');

      expect(goalItem.targetDateFormatted, 'Goal: December 2026');
      expect(generalItem.targetDateFormatted, '');
    });
  });
}
