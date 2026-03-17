import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Import the actual models and service from your project
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';

void main() {
  late FinanceService financeService;

  // This runs before each test, ensuring a fresh service instance
  setUp(() {
    financeService = FinanceService();
  });

  group('FinanceService', () {
    // Group tests for the 'calculateTotal' method
    group('calculateTotal (for Incomes)', () {
      test('should return 0.0 for an empty list of incomes', () {
        final total = financeService.calculateTotal([]);
        expect(total, 0.0);
      });

      test('should correctly sum the amounts of TransactionItems', () {
        final incomes = [
          TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work),
          TransactionItem(name: 'Side Hustle', amount: 750.50, icon: Icons.computer),
        ];
        final total = financeService.calculateTotal(incomes);
        expect(total, 5750.50);
      });
    });

    // Group tests for the 'calculateTotalMonthlyExpenses' method
    group('calculateTotalMonthlyExpenses', () {
      test('should return 0.0 for an empty list of expenses', () {
        final total = financeService.calculateTotalMonthlyExpenses([]);
        expect(total, 0.0);
      });

      test('should correctly sum the monthly payments of ExpenseItems', () {
        final expenses = [
          ExpenseItem(name: 'Car Loan', totalAmount: 15000, monthlyPayment: 450, isPayoff: true, icon: Icons.car_rental),
          ExpenseItem(name: 'Groceries', totalAmount: 0, monthlyPayment: 600, isPayoff: false, icon: Icons.shopping_cart),
        ];
        final total = financeService.calculateTotalMonthlyExpenses(expenses);
        expect(total, 1050);
      });

      test('should normalize weekly and daily expenses to monthly equivalents', () {
        final expenses = [
          ExpenseItem(
            name: 'Daily Coffee',
            totalAmount: 0,
            monthlyPayment: 10,
            isPayoff: true,
            paymentFrequency: PaymentFrequency.daily,
            icon: Icons.local_cafe,
          ),
          ExpenseItem(
            name: 'Weekly Subscription',
            totalAmount: 0,
            monthlyPayment: 25,
            isPayoff: true,
            paymentFrequency: PaymentFrequency.weekly,
            icon: Icons.subscriptions,
          ),
        ];
        final total = financeService.calculateTotalMonthlyExpenses(expenses);
        final expected = (10 * (365 / 12)) + (25 * (52 / 12));
        expect(total, closeTo(expected, 0.01));
      });
    });

    // Group tests for the 'calculateTotalMonthlySavings' method
    group('calculateTotalMonthlySavings', () {
      test('should return 0.0 for an empty list of savings', () {
        final total = financeService.calculateTotalMonthlySavings([]);
        expect(total, 0.0);
      });

      test('should correctly sum the monthly contributions of SavingItems', () {
        final savings = [
          SavingItem(name: 'Vacation Fund', monthlyContribution: 200, type: SavingType.goalBased, icon: Icons.beach_access),
          // THIS IS THE FIX: Changed 'fixedPeriod' to 'fixed'
          SavingItem(name: 'Emergency Fund', monthlyContribution: 350.75, type: SavingType.goalBased, icon: Icons.emergency),
        ];
        final total = financeService.calculateTotalMonthlySavings(savings);
        expect(total, 550.75);
      });
    });

    // Group tests for the main 'calculateDisposableIncome' method
    group('calculateDisposableIncome', () {
      test('should calculate positive disposable income correctly', () {
        final disposable = financeService.calculateDisposableIncome(
          totalIncome: 6000,
          totalMonthlyExpenses: 1500,
          totalMonthlySavings: 500,
        );
        // 6000 - 1500 - 500 = 4000
        expect(disposable, 4000);
      });

      test('should calculate negative disposable income (deficit) correctly', () {
        final disposable = financeService.calculateDisposableIncome(
          totalIncome: 3000,
          totalMonthlyExpenses: 3200,
          totalMonthlySavings: 500,
        );
        // 3000 - 3200 - 500 = -700
        expect(disposable, -700);
      });

      test('should return correct result when there are no expenses or savings', () {
        final disposable = financeService.calculateDisposableIncome(
          totalIncome: 5000,
          totalMonthlyExpenses: 0,
          totalMonthlySavings: 0,
        );
        expect(disposable, 5000);
      });

      test('should return negative result when there is no income', () {
        final disposable = financeService.calculateDisposableIncome(
          totalIncome: 0,
          totalMonthlyExpenses: 1000,
          totalMonthlySavings: 200,
        );
        expect(disposable, -1200);
      });
    });
  });
}
