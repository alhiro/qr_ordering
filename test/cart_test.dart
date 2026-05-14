import 'package:flutter_test/flutter_test.dart';
import 'package:qr_ordering_app/src/models/cart.dart';
import 'package:qr_ordering_app/src/models/menu.dart';

void main() {
  test('cart line total includes quantity and customizations', () {
    const item = MenuItem(
      id: 4,
      name: 'Chicken Ramen',
      description: 'Rich chicken broth',
      price: 14.99,
      categoryId: 2,
      imageUrl: null,
      customizationGroups: [],
    );

    const option = CustomizationOption(
      id: 9,
      name: 'Extra Spicy',
      priceModifier: 1,
    );

    final line = CartLine.create(
      item: item,
      quantity: 2,
      customizations: const [
        CartCustomization(groupId: 3, groupName: 'Spice Level', option: option),
      ],
    );

    expect(line.unitPrice, closeTo(15.99, 0.001));
    expect(line.lineTotal, closeTo(31.98, 0.001));
  });

  test('cart line id is stable for the same item and selected options', () {
    const item = MenuItem(
      id: 1,
      name: 'Edamame',
      description: 'Steamed soybeans',
      price: 5.99,
      categoryId: 1,
      imageUrl: null,
      customizationGroups: [],
    );

    const chili = CustomizationOption(
      id: 3,
      name: 'Chili Flakes',
      priceModifier: 0.5,
    );
    const truffle = CustomizationOption(
      id: 2,
      name: 'Truffle Salt',
      priceModifier: 1.5,
    );

    final first = CartLine.create(
      item: item,
      customizations: const [
        CartCustomization(groupId: 1, groupName: 'Seasoning', option: chili),
        CartCustomization(groupId: 1, groupName: 'Seasoning', option: truffle),
      ],
    );
    final second = CartLine.create(
      item: item,
      customizations: const [
        CartCustomization(groupId: 1, groupName: 'Seasoning', option: truffle),
        CartCustomization(groupId: 1, groupName: 'Seasoning', option: chili),
      ],
    );

    expect(first.id, second.id);
  });
}
