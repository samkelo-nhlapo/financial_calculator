import 'package:financial_calculator/core/models/app_backup.dart';

class BackupPreview {
  const BackupPreview({
    required this.backup,
    required this.isEncrypted,
  });

  final AppBackup backup;
  final bool isEncrypted;

  int get activeItemCount =>
      backup.incomes.length + backup.expenses.length + backup.savings.length;
}
