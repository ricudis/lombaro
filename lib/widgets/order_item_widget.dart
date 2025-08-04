import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Widget for displaying an individual order item
class OrderItemWidget extends StatelessWidget {
  final OrderItem orderItem;
  final VoidCallback? onRemove;

  const OrderItemWidget({
    super.key,
    required this.orderItem,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(orderItem.category),
          child: Text(
            Formatters.getCategoryIcon(orderItem.category.name),
            style: const TextStyle(fontSize: 16),
          ),
        ),
        title: Text(
          orderItem.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${Formatters.formatTime(orderItem.timestamp)} • ${orderItem.quantity}x @ ${Formatters.formatCurrency(orderItem.price)}',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Formatters.formatCurrency(orderItem.totalCost),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                onPressed: onRemove,
                iconSize: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Colors.blue[100]!;
      case ItemCategory.food:
        return Colors.orange[100]!;
      case ItemCategory.service:
        return Colors.purple[100]!;
    }
  }
} 