import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/menu_viewmodel.dart';
import '../data/repositories/menu_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/services/fcm_service.dart';
import '../widgets/menu_item_button.dart' show DishButton;
import '../widgets/order_item_card.dart';
import '../widgets/app_state_widget.dart';
import '../theme/app_colors.dart';
import 'dish_detail_screen.dart';

class MenuScreen extends StatelessWidget {
  final int tableId;

  const MenuScreen({super.key, required this.tableId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => MenuViewModel(
        menuRepository: ctx.read<MenuRepository>(),
        orderRepository: ctx.read<OrderRepository>(),
        fcmService: ctx.read<FcmService>(),
      )..init(tableId),
      child: _MenuView(tableId: tableId),
    );
  }
}

class _MenuView extends StatelessWidget {
  final int tableId;

  const _MenuView({required this.tableId});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MenuViewModel>();
    final label = tableId == 0 ? 'Гость' : 'Стол $tableId';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, label),
            _buildMenuSection(context, vm),
            const SizedBox(height: 8),
            Expanded(child: _buildOrderList(context, vm)),
            _buildFooter(context, vm),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back, color: AppColors.text),
          ),
          Text(
            'Заказ для $label',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, MenuViewModel vm) {
    switch (vm.state) {
      case MenuViewState.loading:
        return const SizedBox(
          height: 130,
          child: AppStateWidget(
            message: 'Загрузка меню...',
            icon: Icons.hourglass_empty,
          ),
        );
      case MenuViewState.error:
        return SizedBox(
          height: 180,
          child: AppStateWidget(
            message: vm.errorMessage,
            icon: Icons.error_outline,
            onRetry: () => context.read<MenuViewModel>().retry(),
          ),
        );
      case MenuViewState.empty:
        return const SizedBox(
          height: 130,
          child: AppStateWidget(
            message: 'Меню пусто',
            icon: Icons.restaurant_menu,
          ),
        );
      case MenuViewState.loaded:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 3.2,
            ),
            itemCount: vm.menuItems.length,
            itemBuilder: (context, index) {
              final item = vm.menuItems[index];
              return DishButton(
                item: item,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DishDetailScreen(
                      item: item,
                      onAdd: () =>
                          context.read<MenuViewModel>().addItem(item),
                    ),
                  ),
                ),
              );
            },
          ),
        );
    }
  }

  Widget _buildOrderList(BuildContext context, MenuViewModel vm) {
    if (vm.orderItems.isEmpty) {
      return Center(
        child: Text(
          'Заказ пуст',
          style: TextStyle(
            color: AppColors.text.withAlpha(128),
            fontSize: 16,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: vm.orderItems.length,
      itemBuilder: (context, index) {
        final item = vm.orderItems[index];
        return OrderItemCard(
          item: item,
          index: index,
          onDelete: () =>
              context.read<MenuViewModel>().deleteItem(item.id!),
        );
      },
    );
  }

  Widget _buildFooter(BuildContext context, MenuViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.elements,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Итого:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              Text(
                '${vm.totalPrice} ₽',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: vm.orderItems.isEmpty
                  ? null
                  : () async {
                      await context.read<MenuViewModel>().sendToKitchen();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Заказ отправлен на кухню!'),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.send),
              label: const Text(
                'Отправить на кухню',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
