import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';// By importing ExpenseItem, we also get the PaymentFrequency enum.
import 'package:financial_calculator/features/finance/models/expense_item.dart';

// --- THIS IS THE FIX ---
// Remove the unnecessary import that was causing the error.
// import 'package:financial_calculator/features/finance/models/payment_frequency.dart';


void main() {
  group('ExpenseItem Model', () {
    // This test verifies the core serialization and deserialization logic.
    test('should correctly perform toJson and fromJson round-trip', () {
      // 1. ARRANGE: Create an instance of the model with all properties set.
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

      // 2. ACT: Convert the model to JSON, then immediately back to a model.
      final json = originalItem.toJson();
      final newItem = ExpenseItem.fromJson(json);

      // 3. ASSERT: Check that every single property of the new model
      // matches the original model.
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
      // ARRANGE: Create an original item.
      final originalItem = ExpenseItem(
        name: 'Student Loan',
        monthlyPayment: 200,
        icon: Icons.school,
        paymentFrequency: PaymentFrequency.monthly,
      );

      // ACT: Use copyWith to create a new version with a different name.
      final updatedItem = originalItem.copyWith(name: 'Grad School Loan');

      // ASSERT:
      expect(updatedItem.name, 'Grad School Loan');
      expect(updatedItem.monthlyPayment, originalItem.monthlyPayment);
      expect(updatedItem.id, originalItem.id);
      expect(updatedItem.icon, originalItem.icon);
      expect(updatedItem.paymentFrequency, originalItem.paymentFrequency);
    });
  });
}
