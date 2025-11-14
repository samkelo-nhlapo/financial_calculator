import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';

void main() {
  group('ExpenseItem Model', () {
    test('should correctly perform toJson and fromJson round-trip', () {
      final originalItem = ExpenseItem(
        id: 'test_id_123',
        name: 'Car Loan',
        monthlyPayment: 350.75,
        totalAmount: 15000.0,
        isPayoff: false,
        paymentFrequency: PaymentFrequency.monthly,
        icon: Icons.directions_car,
        createdAt: DateTime(2023, 10, 26),
      );

      final json = originalItem.toJson();
      final newItem = ExpenseItem.fromJson(json);

      expect(newItem.id, originalItem.id);
      expect(newItem.name, originalItem.name);
      expect(newItem.monthlyPayment, originalItem.monthlyPayment);
      expect(newItem.totalAmount, originalItem.totalAmount);
      expect(newItem.isPayoff, originalItem.isPayoff);
      expect(newItem.paymentFrequency, originalItem.paymentFrequency);
      expect(newItem.createdAt, originalItem.createdAt);
      expect(newItem.icon.codePoint, originalItem.icon.codePoint);
    });

    test('copyWith should create a copy with updated values', () {
      final originalItem = ExpenseItem(
        name: 'Student Loan',
        monthlyPayment: 200,
        icon: Icons.school,
        paymentFrequency: PaymentFrequency.monthly,
      );

      final updatedItem = originalItem.copyWith(name: 'Grad School Loan');

      expect(updatedItem.name, 'Grad School Loan');
      expect(updatedItem.monthlyPayment, originalItem.monthlyPayment);
      expect(updatedItem.id, originalItem.id);
      expect(updatedItem.icon, originalItem.icon);
      expect(updatedItem.paymentFrequency, originalItem.paymentFrequency);
    });
  });
}
