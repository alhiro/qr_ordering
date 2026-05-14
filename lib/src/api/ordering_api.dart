import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/menu.dart';
import '../models/order.dart';

abstract class OrderingApi {
  Future<MenuResponse> fetchMenu(String tableId);
  Future<OrderConfirmation> createOrder(OrderRequest request);
  Future<OrderDetails> fetchOrder(String orderId);
}

OrderingApi buildOrderingApi() {
  const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
  final mockApi = MockOrderingApi();
  if (baseUrl.trim().isEmpty) {
    return mockApi;
  }

  return FallbackOrderingApi(
    primary: HttpOrderingApi(baseUrl: baseUrl),
    fallback: mockApi,
  );
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HttpOrderingApi implements OrderingApi {
  HttpOrderingApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse(
      '$normalized$path',
    ).replace(queryParameters: queryParameters);
  }

  @override
  Future<MenuResponse> fetchMenu(String tableId) async {
    final response = await _client.get(
      _uri('/api/v1/menu', {'table_id': tableId}),
    );
    return MenuResponse.fromJson(_decode(response));
  }

  @override
  Future<OrderConfirmation> createOrder(OrderRequest request) async {
    final response = await _client.post(
      _uri('/api/v1/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );
    return OrderConfirmation.fromJson(_decode(response));
  }

  @override
  Future<OrderDetails> fetchOrder(String orderId) async {
    final response = await _client.get(_uri('/api/v1/orders/$orderId'));
    return OrderDetails.fromJson(_decode(response));
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Server returned ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from server.');
    }
    return decoded;
  }
}

class FallbackOrderingApi implements OrderingApi {
  const FallbackOrderingApi({required this.primary, required this.fallback});

  final OrderingApi primary;
  final OrderingApi fallback;

  @override
  Future<MenuResponse> fetchMenu(String tableId) async {
    try {
      return await primary.fetchMenu(tableId);
    } catch (_) {
      return fallback.fetchMenu(tableId);
    }
  }

  @override
  Future<OrderConfirmation> createOrder(OrderRequest request) async {
    try {
      return await primary.createOrder(request);
    } catch (_) {
      return fallback.createOrder(request);
    }
  }

  @override
  Future<OrderDetails> fetchOrder(String orderId) async {
    try {
      return await primary.fetchOrder(orderId);
    } catch (_) {
      return fallback.fetchOrder(orderId);
    }
  }
}

class MockOrderingApi implements OrderingApi {
  final Map<String, int> _pollCountsByOrderId = <String, int>{};
  int _nextOrderNumber = 1200;

  @override
  Future<MenuResponse> fetchMenu(String tableId) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final data = Map<String, dynamic>.from(_mockMenu);
    data['restaurant'] = {
      ...(data['restaurant'] as Map<String, dynamic>),
      'table_id': tableId,
    };
    return MenuResponse.fromJson(data);
  }

  @override
  Future<OrderConfirmation> createOrder(OrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (request.items.isEmpty) {
      throw const ApiException('Cart is empty.');
    }

    final orderId = 'ORD-${_nextOrderNumber++}';
    _pollCountsByOrderId[orderId] = 0;
    return OrderConfirmation(
      orderId: orderId,
      status: OrderStatus.pending,
      estimatedMinutes: 18,
    );
  }

  @override
  Future<OrderDetails> fetchOrder(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final count = (_pollCountsByOrderId[orderId] ?? 0) + 1;
    _pollCountsByOrderId[orderId] = count;
    final statuses = OrderStatus.values;
    final index = count >= statuses.length ? statuses.length - 1 : count;
    return OrderDetails(
      orderId: orderId,
      status: statuses[index],
      estimatedMinutes: index < 3 ? 18 - (index * 5) : null,
    );
  }
}

const Map<String, dynamic> _mockMenu = {
  'restaurant': {'id': 'R001', 'name': 'Sushi Zen', 'table_id': 'T001'},
  'categories': [
    {'id': 1, 'name': 'Appetizers', 'sort_order': 1},
    {'id': 2, 'name': 'Main Course', 'sort_order': 2},
    {'id': 3, 'name': 'Drinks', 'sort_order': 3},
  ],
  'items': [
    {
      'id': 1,
      'name': 'Edamame',
      'description': 'Steamed soybeans with sea salt',
      'price': 5.99,
      'category_id': 1,
      'image_url': null,
      'customization_groups': [
        {
          'id': 1,
          'name': 'Seasoning',
          'required': false,
          'max_selections': 2,
          'options': [
            {'id': 1, 'name': 'Sea Salt', 'price_modifier': 0},
            {'id': 2, 'name': 'Truffle Salt', 'price_modifier': 1.50},
            {'id': 3, 'name': 'Chili Flakes', 'price_modifier': 0.50},
          ],
        },
      ],
    },
    {
      'id': 2,
      'name': 'Salmon Sashimi',
      'description': 'Fresh Norwegian salmon, 8 pieces',
      'price': 16.99,
      'category_id': 2,
      'image_url': null,
      'customization_groups': [
        {
          'id': 2,
          'name': 'Size',
          'required': true,
          'max_selections': 1,
          'options': [
            {'id': 4, 'name': 'Regular (8pc)', 'price_modifier': 0},
            {'id': 5, 'name': 'Large (12pc)', 'price_modifier': 8.00},
          ],
        },
      ],
    },
    {
      'id': 3,
      'name': 'Green Tea',
      'description': 'Hot Japanese green tea',
      'price': 3.50,
      'category_id': 3,
      'image_url': null,
      'customization_groups': [],
    },
    {
      'id': 4,
      'name': 'Chicken Ramen',
      'description': 'Rich chicken broth with chashu, egg, and noodles',
      'price': 14.99,
      'category_id': 2,
      'image_url': null,
      'customization_groups': [
        {
          'id': 3,
          'name': 'Spice Level',
          'required': true,
          'max_selections': 1,
          'options': [
            {'id': 6, 'name': 'Mild', 'price_modifier': 0},
            {'id': 7, 'name': 'Medium', 'price_modifier': 0},
            {'id': 8, 'name': 'Spicy', 'price_modifier': 0},
            {'id': 9, 'name': 'Extra Spicy', 'price_modifier': 1.00},
          ],
        },
        {
          'id': 4,
          'name': 'Add-ons',
          'required': false,
          'max_selections': 3,
          'options': [
            {'id': 10, 'name': 'Extra Egg', 'price_modifier': 2.00},
            {'id': 11, 'name': 'Extra Chashu', 'price_modifier': 4.00},
            {'id': 12, 'name': 'Corn', 'price_modifier': 1.00},
          ],
        },
      ],
    },
  ],
};
