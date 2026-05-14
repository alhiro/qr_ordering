import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../models/menu.dart';
import '../utils/money.dart';
import 'quantity_stepper.dart';

class AddToCartSelection {
  const AddToCartSelection({
    required this.quantity,
    required this.customizations,
  });

  final int quantity;
  final List<CartCustomization> customizations;
}

class CustomizationSheet extends StatefulWidget {
  const CustomizationSheet({super.key, required this.item});

  final MenuItem item;

  @override
  State<CustomizationSheet> createState() => _CustomizationSheetState();
}

class _CustomizationSheetState extends State<CustomizationSheet> {
  final Map<int, CartCustomization> _selectedByOptionId =
      <int, CartCustomization>{};
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              item.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(item.description),
            const SizedBox(height: 16),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final group in item.customizationGroups)
                    _GroupSelector(
                      group: group,
                      selectedByOptionId: _selectedByOptionId,
                      onChanged: (next) {
                        setState(() {
                          _selectedByOptionId
                            ..clear()
                            ..addAll(next);
                        });
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quantity',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                QuantityStepper(
                  value: _quantity,
                  semanticLabel: '${item.name} quantity',
                  onChanged: (value) {
                    if (value < 1) {
                      return;
                    }
                    setState(() => _quantity = value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _canAdd ? _submit : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text('Add ${formatMoney(_lineTotal)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double get _unitTotal {
    return widget.item.price +
        _selectedByOptionId.values.fold<double>(
          0,
          (sum, customization) => sum + customization.total,
        );
  }

  double get _lineTotal => _unitTotal * _quantity;

  bool get _canAdd {
    return widget.item.customizationGroups.every((group) {
      if (!group.required) {
        return true;
      }
      return _selectedByOptionId.values.any(
        (customization) => customization.groupId == group.id,
      );
    });
  }

  void _submit() {
    Navigator.of(context).pop(
      AddToCartSelection(
        quantity: _quantity,
        customizations: _selectedByOptionId.values.toList(),
      ),
    );
  }
}

class _GroupSelector extends StatelessWidget {
  const _GroupSelector({
    required this.group,
    required this.selectedByOptionId,
    required this.onChanged,
  });

  final CustomizationGroup group;
  final Map<int, CartCustomization> selectedByOptionId;
  final ValueChanged<Map<int, CartCustomization>> onChanged;

  @override
  Widget build(BuildContext context) {
    final selectedInGroup = selectedByOptionId.values
        .where((customization) => customization.groupId == group.id)
        .toList();
    final selectedRadio = selectedInGroup.isEmpty
        ? null
        : selectedInGroup.first.option.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  group.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                group.required ? 'Required' : 'Up to ${group.maxSelections}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final option in group.options)
            group.maxSelections == 1
                ? RadioListTile<int>(
                    value: option.id,
                    groupValue: selectedRadio,
                    onChanged: (_) => _selectSingle(option),
                    title: Text(option.name),
                    secondary: Text(_modifierLabel(option.priceModifier)),
                  )
                : CheckboxListTile(
                    value: selectedByOptionId.containsKey(option.id),
                    onChanged: (_) => _toggleMultiple(option),
                    title: Text(option.name),
                    secondary: Text(_modifierLabel(option.priceModifier)),
                  ),
        ],
      ),
    );
  }

  void _selectSingle(CustomizationOption option) {
    final next = Map<int, CartCustomization>.from(selectedByOptionId)
      ..removeWhere((_, customization) => customization.groupId == group.id);
    next[option.id] = CartCustomization(
      groupId: group.id,
      groupName: group.name,
      option: option,
    );
    onChanged(next);
  }

  void _toggleMultiple(CustomizationOption option) {
    final next = Map<int, CartCustomization>.from(selectedByOptionId);
    if (next.containsKey(option.id)) {
      next.remove(option.id);
    } else {
      final selectedCount = next.values
          .where((customization) => customization.groupId == group.id)
          .length;
      if (selectedCount >= group.maxSelections) {
        return;
      }
      next[option.id] = CartCustomization(
        groupId: group.id,
        groupName: group.name,
        option: option,
      );
    }
    onChanged(next);
  }

  String _modifierLabel(double value) {
    if (value == 0) {
      return 'Free';
    }
    return '+${formatMoney(value)}';
  }
}
