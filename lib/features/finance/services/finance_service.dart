// lib/features/finance/services/finance_service.dart

import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';

class FinanceService {
  /// Calculates the total for a list of simple transactions (like incomes).
  double calculateTotal(List<TransactionItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.amount);
  }

  /// Calculates the total sum of all monthly expense payments.
  double calculateTotalMonthlyExpenses(List<ExpenseItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.monthlyPayment);
  }

  /// Calculates the total sum of all monthly saving contributions.
  double calculateTotalMonthlySavings(List<SavingItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.monthlyContribution);
  }

  /// Calculates the final disposable income after all expenses and savings are accounted for.
  double calculateDisposableIncome({
    required double totalIncome,
    required double totalMonthlyExpenses,
    required double totalMonthlySavings,
  }) {
    return totalIncome - totalMonthlyExpenses - totalMonthlySavings;
  }
}
