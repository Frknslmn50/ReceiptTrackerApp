import 'item.dart';

class Receipt {
  final String id;
  final String vendor;
  final DateTime date;
  final double total;
  final String imagePath;
  final String rawText;
  final List<Item> items;

  Receipt({
    required this.id,
    required this.vendor,
    required this.date,
    required this.total,
    required this.imagePath,
    required this.rawText,
    required this.items,
  });
}