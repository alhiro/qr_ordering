class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.tableId,
  });

  final String id;
  final String name;
  final String tableId;

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      name: json['name'] as String,
      tableId: json['table_id'] as String,
    );
  }
}

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final int sortOrder;

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] as int,
      name: json['name'] as String,
      sortOrder: json['sort_order'] as int,
    );
  }
}

class CustomizationOption {
  const CustomizationOption({
    required this.id,
    required this.name,
    required this.priceModifier,
  });

  final int id;
  final String name;
  final double priceModifier;

  factory CustomizationOption.fromJson(Map<String, dynamic> json) {
    return CustomizationOption(
      id: json['id'] as int,
      name: json['name'] as String,
      priceModifier: (json['price_modifier'] as num).toDouble(),
    );
  }
}

class CustomizationGroup {
  const CustomizationGroup({
    required this.id,
    required this.name,
    required this.required,
    required this.maxSelections,
    required this.options,
  });

  final int id;
  final String name;
  final bool required;
  final int maxSelections;
  final List<CustomizationOption> options;

  factory CustomizationGroup.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? <dynamic>[];
    return CustomizationGroup(
      id: json['id'] as int,
      name: json['name'] as String,
      required: json['required'] as bool,
      maxSelections: json['max_selections'] as int,
      options: rawOptions
          .map(
            (option) =>
                CustomizationOption.fromJson(option as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    required this.imageUrl,
    required this.customizationGroups,
  });

  final int id;
  final String name;
  final String description;
  final double price;
  final int categoryId;
  final String? imageUrl;
  final List<CustomizationGroup> customizationGroups;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final rawGroups =
        json['customization_groups'] as List<dynamic>? ?? <dynamic>[];
    return MenuItem(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      categoryId: json['category_id'] as int,
      imageUrl: json['image_url'] as String?,
      customizationGroups: rawGroups
          .map(
            (group) =>
                CustomizationGroup.fromJson(group as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class MenuResponse {
  const MenuResponse({
    required this.restaurant,
    required this.categories,
    required this.items,
  });

  final Restaurant restaurant;
  final List<MenuCategory> categories;
  final List<MenuItem> items;

  factory MenuResponse.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'] as List<dynamic>? ?? <dynamic>[];
    final rawItems = json['items'] as List<dynamic>? ?? <dynamic>[];
    final categories =
        rawCategories
            .map(
              (category) =>
                  MenuCategory.fromJson(category as Map<String, dynamic>),
            )
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return MenuResponse(
      restaurant: Restaurant.fromJson(
        json['restaurant'] as Map<String, dynamic>,
      ),
      categories: categories,
      items: rawItems
          .map((item) => MenuItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
