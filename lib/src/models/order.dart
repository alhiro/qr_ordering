enum OrderStatus {
  pending,
  confirmed,
  preparing,
  ready,
  served;

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.served:
        return 'Served';
    }
  }

  static OrderStatus fromWire(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => OrderStatus.pending,
    );
  }
}

class OrderCustomizationInput {
  const OrderCustomizationInput({
    required this.optionId,
    required this.quantity,
  });

  final int optionId;
  final int quantity;

  Map<String, dynamic> toJson() {
    return {'option_id': optionId, 'quantity': quantity};
  }
}

class OrderItemInput {
  const OrderItemInput({
    required this.menuItemId,
    required this.quantity,
    required this.customizations,
  });

  final int menuItemId;
  final int quantity;
  final List<OrderCustomizationInput> customizations;

  Map<String, dynamic> toJson() {
    return {
      'menu_item_id': menuItemId,
      'quantity': quantity,
      'customizations': customizations
          .map((customization) => customization.toJson())
          .toList(),
    };
  }
}

class OrderRequest {
  const OrderRequest({
    required this.tableId,
    required this.items,
    required this.customerNote,
  });

  final String tableId;
  final List<OrderItemInput> items;
  final String customerNote;

  Map<String, dynamic> toJson() {
    return {
      'table_id': tableId,
      'items': items.map((item) => item.toJson()).toList(),
      'customer_note': customerNote,
    };
  }
}

class OrderConfirmation {
  const OrderConfirmation({
    required this.orderId,
    required this.status,
    this.estimatedMinutes,
  });

  final String orderId;
  final OrderStatus status;
  final int? estimatedMinutes;

  factory OrderConfirmation.fromJson(Map<String, dynamic> json) {
    return OrderConfirmation(
      orderId: (json['order_id'] ?? json['id']).toString(),
      status: OrderStatus.fromWire((json['status'] ?? 'pending') as String),
      estimatedMinutes: json['estimated_preparation_minutes'] as int?,
    );
  }
}

class OrderDetails {
  const OrderDetails({
    required this.orderId,
    required this.status,
    this.estimatedMinutes,
  });

  final String orderId;
  final OrderStatus status;
  final int? estimatedMinutes;

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      orderId: (json['order_id'] ?? json['id']).toString(),
      status: OrderStatus.fromWire((json['status'] ?? 'pending') as String),
      estimatedMinutes: json['estimated_preparation_minutes'] as int?,
    );
  }
}
