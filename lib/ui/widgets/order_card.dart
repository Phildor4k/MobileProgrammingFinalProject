import 'package:flutter/material.dart';
import '../../models/service_order.dart';
import 'status_badge.dart';

/// Formats UZS amounts cleanly with space separators (e.g. 150 000 UZS).
String formatUzs(double amount) {
  final raw = amount.round().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    final reverseIndex = raw.length - i;
    if (i > 0 && reverseIndex % 3 == 0) buffer.write(' ');
    buffer.write(raw[i]);
  }
  return '$buffer UZS';
}

/// Reusable card displaying a ServiceOrder summary and optional action buttons.
class OrderCard extends StatelessWidget {
  final ServiceOrder order;
  final VoidCallback onTap;
  final Widget? trailingAction;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.trailingAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.serviceType,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  StatusBadge(label: order.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${order.clientName} • ${order.district} district',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (order.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  order.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatUzs(order.price),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  ?trailingAction,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
