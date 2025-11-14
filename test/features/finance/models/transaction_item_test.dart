import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_calculator/features/finance/models/transaction_item.dart';

void main() {
  group('TransactionItem Model', () {
    test('should correctly create an object with the constructor', () {
      final transaction = TransactionItem(
        name: 'Salary',
        amount: 3500.0,
        icon: Icons.work,
      );

      expect(transaction, isA<TransactionItem>());
      expect(transaction.name, 'Salary');
      expect(transaction.amount, 3500.0);
      expect(transaction.icon, Icons.work);
      expect(transaction.id, isA<String>());
      expect(transaction.id, isNotEmpty);
      expect(transaction.createdAt, isA<DateTime>());
    });

    test('toJson should return a valid JSON map', () {
      final transaction = TransactionItem(
        name: 'Freelance Gig',
        amount: 500.0,
        icon: Icons.computer,
      );

      final json = transaction.toJson();

      expect(json, containsPair('name', 'Freelance Gig'));
      expect(json, containsPair('amount', 500.0));
      expect(json, containsPair('icon', Icons.computer.codePoint));
      expect(json, contains('id'));
      expect(json['id'], isA<String>());
      expect(json, contains('createdAt'));
      expect(json['createdAt'], isA<String>());
    });

    test('fromJson should create a valid TransactionItem from a JSON map', () {
      final now = DateTime.now();
      final json = {
        'id': 'test-id-123',
        'name': 'Investment Return',
        'amount': 120.50,
        'icon': Icons.trending_up.codePoint,
        'createdAt': now.toIso8601String(),
      };

      final transaction = TransactionItem.fromJson(json);

      expect(transaction, isA<TransactionItem>());
      expect(transaction.id, 'test-id-123');
      expect(transaction.name, 'Investment Return');
      expect(transaction.amount, 120.50);
      expect(transaction.icon.codePoint, Icons.trending_up.codePoint);
      expect(transaction.createdAt.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    });

    test('should remain consistent after a full toJson -> fromJson cycle', () {
      final originalTransaction = TransactionItem(
        name: 'Side Hustle',
        amount: 250.0,
        icon: Icons.palette,
      );

      final json = originalTransaction.toJson();
      final reconstructedTransaction = TransactionItem.fromJson(json);

      expect(reconstructedTransaction.id, originalTransaction.id);
      expect(reconstructedTransaction.name, originalTransaction.name);
      expect(reconstructedTransaction.amount, originalTransaction.amount);
      expect(reconstructedTransaction.icon.codePoint, originalTransaction.icon.codePoint);
      expect(reconstructedTransaction.createdAt, originalTransaction.createdAt);
    });
  });
}
