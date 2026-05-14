import 'menu.dart';
import 'order.dart';

class CartCustomization {
  const CartCustomization({
    required this.groupId,
    required this.groupName,
    required this.option,
    this.quantity = 1,
  });

  final int groupId;
  final String groupName;
  final CustomizationOption option;
  final int quantity;

  double get total => option.priceModifier * quantity;
}

class CartLine {
  const CartLine({
    required this.id,
    required this.item,
    required this.quantity,
    required this.customizations,
  });

  final String id;
  final MenuItem item;
  final int quantity;
  final List<CartCustomization> customizations;

  factory CartLine.create({
    required MenuItem item,
    required List<CartCustomization> customizations,
    int quantity = 1,
  }) {
    final sortedOptionIds =
        customizations.map((customization) => customization.option.id).toList()
          ..sort();
    return CartLine(
      id: '${item.id}:${sortedOptionIds.join(',')}',
      item: item,
      quantity: quantity,
      customizations: customizations,
    );
  }

  double get customizationTotal {
    return customizations.fold<double>(
      0,
      (sum, customization) => sum + customization.total,
    );
  }

  double get unitPrice => item.price + customizationTotal;

  double get lineTotal => unitPrice * quantity;

  CartLine copyWith({int? quantity}) {
    return CartLine(
      id: id,
      item: item,
      quantity: quantity ?? this.quantity,
      customizations: customizations,
    );
  }

  OrderItemInput toOrderItemInput() {
    return OrderItemInput(
      menuItemId: item.id,
      quantity: quantity,
      customizations: customizations
          .map(
            (customization) => OrderCustomizationInput(
              optionId: customization.option.id,
              quantity: customization.quantity,
            ),
          )
          .toList(),
    );
  }
}
