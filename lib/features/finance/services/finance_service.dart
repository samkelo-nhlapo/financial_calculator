// lib/features/finance/services/finance_service.dart

import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';

class FinanceService {
  double calculateTotal(List<TransactionItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.amount);
  }

  double calculateTotalMonthlyExpenses(List<ExpenseItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.monthlyEquivalent);
  }

  double calculateTotalMonthlySavings(List<SavingItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.monthlyContribution);
  }

  double calculateDisposableIncome({
    required double totalIncome,
    required double totalMonthlyExpenses,
    required double totalMonthlySavings,
  }) {
    return totalIncome - totalMonthlyExpenses - totalMonthlySavings;
  }
}
