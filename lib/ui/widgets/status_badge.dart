import 'package:flutter/material.dart';

/// Displays a colored status pill for order states or provider availability.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color? color;

  const StatusBadge({super.key, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? _colorForLabel(label, Theme.of(context).colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: resolved.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: resolved.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: resolved,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _colorForLabel(String text, ColorScheme scheme) {
    switch (text.toLowerCase()) {
      case 'active':
      case 'online':
        return Colors.green.shade700;
      case 'pending':
      case 'urgent':
        return Colors.orange.shade800;
      case 'finished':
      case 'completed':
        return Colors.blue.shade700;
      case 'emergency':
        return scheme.error;
      default:
        return scheme.primary;
    }
  }
}
