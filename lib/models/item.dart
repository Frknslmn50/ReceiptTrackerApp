class Item {
  final String id;
  final String receiptId;
  final String name;
  final int quantity;
  final double price;
  final String? type; // Optional field for item type

  Item({
    required this.id,
    required this.receiptId,
    required this.name,
    required this.quantity,
    required this.price,
    this.type,
  });
}