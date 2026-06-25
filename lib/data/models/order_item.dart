class OrderItem {
  final int? id;
  final int tableId;
  final String name;
  final int price;
  final int quantity;

  const OrderItem({
    this.id,
    required this.tableId,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'tableId': tableId,
        'name': name,
        'price': price,
        'quantity': quantity,
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        id: map['id'] as int?,
        tableId: map['tableId'] as int,
        name: map['name'] as String,
        price: map['price'] as int,
        quantity: map['quantity'] as int,
      );
}
