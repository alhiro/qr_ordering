import 'package:flutter/material.dart';

import '../components/customization_sheet.dart';
import '../components/menu_item_card.dart';
import '../models/menu.dart';
import '../state/app_scope.dart';
import '../utils/money.dart';
import 'cart_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final menu = state.menu;

    if (menu == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Menu')),
        body: const Center(child: Text('Menu is unavailable.')),
      );
    }

    return DefaultTabController(
      length: menu.categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(menu.restaurant.name),
              Text(
                'Table ${state.tableId ?? menu.restaurant.tableId}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Cart',
              onPressed: () => _openCart(context),
              icon: Badge(
                isLabelVisible: state.cartItemCount > 0,
                label: Text('${state.cartItemCount}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              for (final category in menu.categories) Tab(text: category.name),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBar(
                leading: const Icon(Icons.search),
                hintText: 'Search menu',
                onChanged: state.updateSearch,
              ),
            ),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MaterialBanner(
                  content: Text(state.errorMessage!),
                  leading: const Icon(Icons.info_outline),
                  actions: [
                    TextButton(
                      onPressed: ScaffoldMessenger.of(
                        context,
                      ).hideCurrentMaterialBanner,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final category in menu.categories)
                    _MenuCategoryList(category: category),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: state.cartItemCount == 0
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    onPressed: () => _openCart(context),
                    icon: const Icon(Icons.shopping_bag),
                    label: Text(
                      'View cart • ${state.cartItemCount} • ${formatMoney(state.subtotal)}',
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void _openCart(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CartScreen()));
  }
}

class _MenuCategoryList extends StatelessWidget {
  const _MenuCategoryList({required this.category});

  final MenuCategory category;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.itemsForCategory(category.id);

    if (items.isEmpty) {
      return const Center(child: Text('No items found.'));
    }

    return RefreshIndicator(
      onRefresh: () => state.loadMenu(state.tableId ?? 'T001'),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return MenuItemCard(item: item, onAdd: () => _addItem(context, item));
        },
      ),
    );
  }

  Future<void> _addItem(BuildContext context, MenuItem item) async {
    final state = AppScope.of(context);
    final selection = await showModalBottomSheet<AddToCartSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => CustomizationSheet(item: item),
    );

    if (selection == null) {
      return;
    }

    state.addToCart(
      item,
      selection.customizations,
      quantity: selection.quantity,
    );
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${selection.quantity}x ${item.name} added to cart.'),
      ),
    );
  }
}
