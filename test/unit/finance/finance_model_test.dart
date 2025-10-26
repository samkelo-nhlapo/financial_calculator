import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Correctly import the TransactionItem model from its actual path
import 'package:financial_calculator/features/finance/models/transaction_item.dart';void main() {
  // Group all tests related to the TransactionItem model
  group('TransactionItem Model', () {
    // 1. Test the standard constructor
    test('should correctly create an object with the constructor', () {
      // Arrange
      const transaction = TransactionItem(
        name: 'Salary',
        amount: 3500.0,
        icon: Icons.work,
      );

      // Assert
      expect(transaction, isA<TransactionItem>());
      expect(transaction.name, 'Salary');
      expect(transaction.amount, 3500.0);
      expect(transaction.icon, Icons.work);
    });

    // 2. Test the toJson factory method for serialization
    test('toJson should return a valid JSON map', () {
      // Arrange
      const transaction = TransactionItem(
        name: 'Freelance Gig',
        amount: 500.0,
        icon: Icons.computer,
      );

      // Act
      final json = transaction.toJson();

      // Assert
      // The expected map should match the structure of your toJson method
      final expectedJson = {
        'name': 'Freelance Gig',
        'amount': 500.0,
        'icon': Icons.computer.codePoint, // We check against the icon's codePoint
      };
      expect(json, equals(expectedJson));
    });

    // 3. Test the fromJson factory method for deserialization
    test('fromJson should create a valid TransactionItem from a JSON map', () {
      // Arrange
      // This is the kind of map we'd expect to get from storage
      final json = {
        'name': 'Investment Return',
        'amount': 120.50,
        'icon': Icons.trending_up.codePoint, // Stored as an integer
      };

      // Act
      final transaction = TransactionItem.fromJson(json);

      // Assert
      expect(transaction, isA<TransactionItem>());
      expect(transaction.name, 'Investment Return');
      expect(transaction.amount, 120.50);
      // The icon's codePoint should match the original
      expect(transaction.icon.codePoint, Icons.trending_up.codePoint);
    });

    // 4. Test the full serialization/deserialization loop
    test('should remain consistent after a full toJson -> fromJson cycle', () {
      // Arrange: Create an initial object
      const originalTransaction = TransactionItem(
        name: 'Side Hustle',
        amount: 250.0,
        icon: Icons.palette,
      );

      // Act: Convert it to JSON, and then convert it back to an object
      final json = originalTransaction.toJson();
      final reconstructedTransaction = TransactionItem.fromJson(json);

      // Assert: The reconstructed object should have the exact same data
      expect(reconstructedTransaction.name, originalTransaction.name);
      expect(reconstructedTransaction.amount, originalTransaction.amount);
      expect(reconstructedTransaction.icon.codePoint, originalTransaction.icon.codePoint);
    });
  });
}
