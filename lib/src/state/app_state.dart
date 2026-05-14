import 'package:flutter/foundation.dart';

import '../api/ordering_api.dart';
import '../models/cart.dart';
import '../models/menu.dart';
import '../models/order.dart';

class AppState extends ChangeNotifier {
  AppState({required OrderingApi api}) : _api = api;

  final OrderingApi _api;

  String? tableId;
  MenuResponse? menu;
  bool isLoadingMenu = false;
  bool isSubmittingOrder = false;
  bool isRefreshingOrder = false;
  String? errorMessage;
  String searchQuery = '';
  String customerNote = '';
  OrderDetails? activeOrder;

  final List<CartLine> _cart = <CartLine>[];

  List<CartLine> get cart => List.unmodifiable(_cart);

  int get cartItemCount {
    return _cart.fold<int>(0, (sum, line) => sum + line.quantity);
  }

  double get subtotal {
    return _cart.fold<double>(0, (sum, line) => sum + line.lineTotal);
  }

  List<MenuItem> itemsForCategory(int categoryId) {
    final currentMenu = menu;
    if (currentMenu == null) {
      return <MenuItem>[];
    }

    final query = searchQuery.trim().toLowerCase();
    return currentMenu.items.where((item) {
      final matchesCategory = item.categoryId == categoryId;
      final matchesQuery =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> loadMenu(String nextTableId) async {
    tableId = nextTableId;
    isLoadingMenu = true;
    errorMessage = null;
    notifyListeners();

    try {
      menu = await _api.fetchMenu(nextTableId);
    } catch (error) {
      errorMessage = _friendlyMessage(error);
    } finally {
      isLoadingMenu = false;
      notifyListeners();
    }
  }

  void updateSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void updateCustomerNote(String value) {
    customerNote = value;
    notifyListeners();
  }

  void addToCart(
    MenuItem item,
    List<CartCustomization> customizations, {
    int quantity = 1,
  }) {
    if (quantity <= 0) {
      return;
    }

    final line = CartLine.create(
      item: item,
      customizations: customizations,
      quantity: quantity,
    );
    final existingIndex = _cart.indexWhere(
      (cartLine) => cartLine.id == line.id,
    );

    if (existingIndex == -1) {
      _cart.add(line);
    } else {
      final existing = _cart[existingIndex];
      _cart[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    }
    notifyListeners();
  }

  void updateCartLineQuantity(String lineId, int quantity) {
    final index = _cart.indexWhere((line) => line.id == lineId);
    if (index == -1) {
      return;
    }

    if (quantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void removeCartLine(String lineId) {
    _cart.removeWhere((line) => line.id == lineId);
    notifyListeners();
  }

  Future<OrderDetails?> submitOrder() async {
    final currentTableId = tableId;
    if (currentTableId == null) {
      errorMessage = 'Scan a valid table QR before ordering.';
      notifyListeners();
      return null;
    }

    if (_cart.isEmpty) {
      errorMessage = 'Your cart is empty.';
      notifyListeners();
      return null;
    }

    isSubmittingOrder = true;
    errorMessage = null;
    notifyListeners();

    try {
      final confirmation = await _api.createOrder(
        OrderRequest(
          tableId: currentTableId,
          items: _cart.map((line) => line.toOrderItemInput()).toList(),
          customerNote: customerNote.trim(),
        ),
      );
      activeOrder = OrderDetails(
        orderId: confirmation.orderId,
        status: confirmation.status,
        estimatedMinutes: confirmation.estimatedMinutes,
      );
      _cart.clear();
      customerNote = '';
      return activeOrder;
    } catch (error) {
      errorMessage = _friendlyMessage(error);
      return null;
    } finally {
      isSubmittingOrder = false;
      notifyListeners();
    }
  }

  Future<void> refreshOrder() async {
    final orderId = activeOrder?.orderId;
    if (orderId == null) {
      return;
    }

    isRefreshingOrder = true;
    notifyListeners();

    try {
      activeOrder = await _api.fetchOrder(orderId);
      errorMessage = null;
    } catch (error) {
      errorMessage = _friendlyMessage(error);
    } finally {
      isRefreshingOrder = false;
      notifyListeners();
    }
  }

  String _friendlyMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
