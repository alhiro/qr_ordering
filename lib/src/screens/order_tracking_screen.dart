import 'dart:async';

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../state/app_scope.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppScope.of(context).refreshOrder();
    });
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      AppScope.of(context).refreshOrder();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final order = state.activeOrder;

    return Scaffold(
      appBar: AppBar(title: const Text('Order status')),
      body: order == null
          ? const Center(child: Text('No active order.'))
          : RefreshIndicator(
              onRefresh: state.refreshOrder,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Order ${order.orderId}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Current status: ${order.status.label}'),
                  if (order.estimatedMinutes != null) ...[
                    const SizedBox(height: 6),
                    Text('Estimated prep time: ${order.estimatedMinutes} min'),
                  ],
                  const SizedBox(height: 24),
                  for (final status in OrderStatus.values)
                    _StatusRow(
                      status: status,
                      isActive: status.index <= order.status.index,
                      isCurrent: status == order.status,
                    ),
                  const SizedBox(height: 12),
                  if (state.isRefreshingOrder)
                    const LinearProgressIndicator(minHeight: 3),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.status,
    required this.isActive,
    required this.isCurrent,
  });

  final OrderStatus status;
  final bool isActive;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isActive ? scheme.primary : Colors.black26;

    return Semantics(
      label: '${status.label} status',
      selected: isCurrent,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color,
              child: Icon(
                isActive ? Icons.check : Icons.schedule,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                status.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
