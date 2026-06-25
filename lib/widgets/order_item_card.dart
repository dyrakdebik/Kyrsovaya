import 'package:flutter/material.dart';
import '../data/models/order_item.dart';
import '../theme/app_colors.dart';

class OrderItemCard extends StatelessWidget {
  final OrderItem item;
  final int index;
  final VoidCallback onDelete;

  const OrderItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.elements,
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        dense: true,
        title: Text(
          '${index + 1}. ${item.name} — ${item.price} ₽',
          style: TextStyle(color: AppColors.text, fontSize: 14),
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: AppColors.text),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
