import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/order_item.dart';
import '../data/repositories/order_repository.dart';
import '../theme/app_colors.dart';
import 'menu_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _ordersVersion = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_fadeController);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _openMenu(int tableId) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => MenuScreen(tableId: tableId),
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: IndexedStack(
            index: _currentIndex,
            children: [
              _TablesTab(onTableTap: _openMenu),
              _OrdersTab(key: ValueKey(_ordersVersion)),
              const _AboutTab(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() {
            if (i == 1) _ordersVersion++;
            _currentIndex = i;
          });
        },
        backgroundColor: AppColors.elements,
        selectedItemColor: AppColors.text,
        unselectedItemColor: AppColors.text.withAlpha(120),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.table_restaurant),
            label: 'Столы',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Заказы',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: 'О нас',
          ),
        ],
      ),
    );
  }
}

// ─── Вкладка «Столы» ────────────────────────────────────────────────────────

class _TablesTab extends StatelessWidget {
  final void Function(int) onTableTap;

  const _TablesTab({required this.onTableTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            'MosRest',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Выберите стол',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.text.withAlpha(178),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: 15,
              itemBuilder: (context, index) {
                final tableNumber = index + 1;
                return ElevatedButton(
                  onPressed: () => onTableTap(tableNumber),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.elements,
                    foregroundColor: AppColors.text,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.person_outline,
                        color: Colors.green,
                        size: 32,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Стол $tableNumber',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─── Вкладка «Заказы» ───────────────────────────────────────────────────────

class _OrdersTab extends StatefulWidget {
  const _OrdersTab({super.key});

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  late Future<List<OrderItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<OrderItem>> _load() =>
      context.read<OrderRepository>().getAll();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OrderItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.green),
          );
        }

        final orders = snapshot.data ?? [];

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 64,
                  color: AppColors.text.withAlpha(100),
                ),
                const SizedBox(height: 16),
                Text(
                  'Активных заказов нет',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.text.withAlpha(150),
                  ),
                ),
              ],
            ),
          );
        }

        final grouped = <int, List<OrderItem>>{};
        for (final item in orders) {
          grouped.putIfAbsent(item.tableId, () => []).add(item);
        }

        return RefreshIndicator(
          color: Colors.green,
          onRefresh: () {
            setState(() => _future = _load());
            return _future;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            children: [
              Text(
                'Активные заказы',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 16),
              ...grouped.entries.map((entry) {
                final tableId = entry.key;
                final items = entry.value;
                final total = items.fold<int>(
                  0,
                  (sum, i) => sum + i.price * i.quantity,
                );
                return Card(
                  color: AppColors.elements,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Стол $tableId',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              '$total ₽',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: TextStyle(color: AppColors.text),
                                  ),
                                ),
                                Text(
                                  '${item.price} ₽ × ${item.quantity}',
                                  style: TextStyle(
                                    color: AppColors.text.withAlpha(180),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ─── Вкладка «О нас» ────────────────────────────────────────────────────────

class _AboutTab extends StatelessWidget {
  const _AboutTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'MosRest',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ),
          Center(
            child: Text(
              'Ресторан итальянской кухни',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.text.withAlpha(180),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.elements,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.restaurant,
                  size: 64,
                  color: AppColors.text.withAlpha(100),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _InfoCard(
            icon: Icons.info_outline,
            title: 'О ресторане',
            content:
                'MosRest — ресторан аутентичной итальянской кухни в самом '
                'сердце Москвы. Мы предлагаем блюда по рецептам шеф-поваров '
                'из Италии: пасту, пиццу, ризотто и десерты. Уютная атмосфера '
                'и высокий уровень сервиса делают каждый визит незабываемым.',
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.location_on_outlined,
            title: 'Адрес',
            content: 'г. Москва, ул. Тверская, д. 12\nМетро: Тверская, Пушкинская',
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.access_time,
            title: 'Режим работы',
            content:
                'Понедельник — пятница: 10:00 — 23:00\n'
                'Суббота — воскресенье: 10:00 — 00:00',
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.phone_outlined,
            title: 'Телефон',
            content: '+7 (495) 123-45-67',
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.elements,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.text, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.text.withAlpha(180),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
