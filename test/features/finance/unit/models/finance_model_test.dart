import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Correctly import the TransactionItem model from its actual path
import 'package:financial_calculator/features/finance/models/transaction_item.dart';

void main() {
  // Group all tests related to the TransactionItem model
  group('TransactionItem Model', () {
    // 1. Test the standard constructor
    test('should correctly create an object with the constructor', () {
      // Arrange
      // SOLUTION: Remove 'const' because the TransactionItem constructor is no longer const.
      // Use 'final' for a variable that is assigned once.
      final transaction = TransactionItem(
        name: 'Salary',
        amount: 3500.0,
        icon: Icons.work,
      );

      // Assert
      expect(transaction, isA<TransactionItem>());
      expect(transaction.name, 'Salary');
      expect(transaction.amount, 3500.0);
      expect(transaction.icon, Icons.work);
      // Also test the new fields that are auto-generated
      expect(transaction.id, isA<String>());
      expect(transaction.id, isNotEmpty);
      expect(transaction.createdAt, isA<DateTime>());
    });

    // 2. Test the toJson factory method for serialization
    test('toJson should return a valid JSON map', () {
      // Arrange
      // SOLUTION: Remove 'const'.
      final transaction = TransactionItem(
        name: 'Freelance Gig',
        amount: 500.0,
        icon: Icons.computer,
      );

      // Act
      final json = transaction.toJson();

      // Assert
      // The expected map should now include the id and createdAt fields.
      // We check the keys exist and have the correct type, not the exact value.
      expect(json, containsPair('name', 'Freelance Gig'));
      expect(json, containsPair('amount', 500.0));
      expect(json, containsPair('icon', Icons.computer.codePoint));
      expect(json, contains('id'));
      expect(json['id'], isA<String>());
      expect(json, contains('createdAt'));
      expect(json['createdAt'], isA<String>());
    });

    // 3. Test the fromJson factory method for deserialization
    test('fromJson should create a valid TransactionItem from a JSON map', () {
      // Arrange
      final now = DateTime.now();
      final json = {
        'id': 'test-id-123',
        'name': 'Investment Return',
        'amount': 120.50,
        'icon': Icons.trending_up.codePoint,
        'createdAt': now.toIso8601String(),
      };

      // Act
      final transaction = TransactionItem.fromJson(json);

      // Assert
      expect(transaction, isA<TransactionItem>());
      expect(transaction.id, 'test-id-123');
      expect(transaction.name, 'Investment Return');
      expect(transaction.amount, 120.50);
      expect(transaction.icon.codePoint, Icons.trending_up.codePoint);
      // Compare milliseconds since epoch to avoid minor precision differences
      expect(transaction.createdAt.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    });

    // 4. Test the full serialization/deserialization loop
    test('should remain consistent after a full toJson -> fromJson cycle', () {
      // Arrange: Create an initial object
      // SOLUTION: Remove 'const'.
      final originalTransaction = TransactionItem(
        name: 'Side Hustle',
        amount: 250.0,
        icon: Icons.palette,
      );

      // Act: Convert it to JSON, and then convert it back to an object
      final json = originalTransaction.toJson();
      final reconstructedTransaction = TransactionItem.fromJson(json);

      // Assert: The reconstructed object should have the exact same data
      expect(reconstructedTransaction.id, originalTransaction.id);
      expect(reconstructedTransaction.name, originalTransaction.name);
      expect(reconstructedTransaction.amount, originalTransaction.amount);
      expect(reconstructedTransaction.icon.codePoint, originalTransaction.icon.codePoint);
      expect(reconstructedTransaction.createdAt, originalTransaction.createdAt);
    });
  });
}
