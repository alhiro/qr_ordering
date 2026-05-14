import 'package:flutter/material.dart';

import '../components/quantity_stepper.dart';
import '../models/cart.dart';
import '../state/app_scope.dart';
import '../utils/money.dart';
import 'order_tracking_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cart = state.cart;

    return Scaffold(
      appBar: AppBar(title: const Text('Your order')),
      body: cart.isEmpty
          ? const Center(child: Text('Your cart is empty.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final line in cart) _CartLineTile(line: line),
                const SizedBox(height: 16),
                TextField(
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Customer note',
                    hintText: 'No MSG please',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes),
                  ),
                  onChanged: state.updateCustomerNote,
                ),
                const SizedBox(height: 16),
                if (state.errorMessage != null)
                  Text(
                    state.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Text('Subtotal'),
                        const Spacer(),
                        Text(
                          formatMoney(state.subtotal),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.isSubmittingOrder
                            ? null
                            : () => _submit(context),
                        icon: state.isSubmittingOrder
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                        label: const Text('Submit order'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final state = AppScope.of(context);
    final confirmed = await _showOrderConfirmation(context);
    if (!context.mounted || !confirmed) {
      return;
    }

    final order = await state.submitOrder();
    if (!context.mounted || order == null) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const OrderTrackingScreen()),
    );
  }

  Future<bool> _showOrderConfirmation(BuildContext context) async {
    final state = AppScope.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm order'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Table ${state.tableId ?? '-'}'),
                  const SizedBox(height: 12),
                  for (final line in state.cart) _ConfirmationLine(line: line),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Text('Subtotal'),
                      const Spacer(),
                      Text(
                        formatMoney(state.subtotal),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  if (state.customerNote.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('Note', style: Theme.of(context).textTheme.labelLarge),
                    Text(state.customerNote.trim()),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Review cart'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.check),
              label: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}

class _ConfirmationLine extends StatelessWidget {
  const _ConfirmationLine({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${line.quantity}x ${line.item.name}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(formatMoney(line.lineTotal)),
            ],
          ),
          if (line.customizations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                line.customizations
                    .map(
                      (customization) =>
                          '${customization.groupName}: ${customization.option.name}',
                    )
                    .join('\n'),
                style: textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    line.item.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () => state.removeCartLine(line.id),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (line.customizations.isNotEmpty) ...[
              const SizedBox(height: 4),
              for (final customization in line.customizations)
                Text(
                  '${customization.groupName}: ${customization.option.name}'
                  '${customization.option.priceModifier == 0 ? '' : ' (+${formatMoney(customization.option.priceModifier)})'}',
                  style: textTheme.bodySmall,
                ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                QuantityStepper(
                  value: line.quantity,
                  semanticLabel: '${line.item.name} quantity',
                  onChanged: (value) {
                    state.updateCartLineQuantity(line.id, value);
                  },
                ),
                const Spacer(),
                Text(
                  formatMoney(line.lineTotal),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
