// lib/features/finance/models/deleted_item.dart

import 'category.dart';

class DeletedItem {
  final Object item;
  final Category category;

  DeletedItem({
    required this.item,
    required this.category,
  });
}
