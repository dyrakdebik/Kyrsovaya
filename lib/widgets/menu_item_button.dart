import 'package:flutter/material.dart';
import '../data/models/menu_item.dart';
import '../theme/app_colors.dart';

class DishButton extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onTap;

  const DishButton({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.elements,
        foregroundColor: AppColors.text,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(
        '${item.name}  ${item.price}₽',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}
