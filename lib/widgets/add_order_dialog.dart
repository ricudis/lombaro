import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Dialog for adding orders to a visit
class AddOrderDialog extends StatefulWidget {
  final List<MenuItem> menuItems;

  const AddOrderDialog({
    super.key,
    required this.menuItems,
  });

  @override
  State<AddOrderDialog> createState() => _AddOrderDialogState();
}

class _AddOrderDialogState extends State<AddOrderDialog> {
  final _formKey = GlobalKey<FormBuilderState>();
  final List<OrderItem> _selectedItems = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Order'),
      content: SizedBox(
        width: 500,
        height: 600,
        child: FormBuilder(
          key: _formKey,
          child: Column(
            children: [
              // Menu items selection
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Items:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: widget.menuItems.length,
                        itemBuilder: (context, index) {
                          final item = widget.menuItems[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    _getCategoryColor(item.category),
                                child: Icon(
                                  _getCategoryIcon(item.category),
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(item.name),
                              subtitle: Text(
                                '${Formatters.formatCurrency(item.price)} • ${item.category.name}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () => _decreaseQuantity(item),
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text(
                                    '${_getItemQuantity(item.id)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _increaseQuantity(item),
                                    icon: const Icon(Icons.add),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Selected items summary
              if (_selectedItems.isNotEmpty) ...[
                const Divider(),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selected Items:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ..._selectedItems.map((item) {
                        return Text(
                          '${item.name} x${item.quantity} - ${Formatters.formatCurrency(item.totalCost)}',
                        );
                      }),
                      const Divider(),
                      Text(
                        'Total: ${Formatters.formatCurrency(_getTotalCost())}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedItems.isNotEmpty ? () => _submitOrder() : null,
          child: const Text('Add Order'),
        ),
      ],
    );
  }

  void _increaseQuantity(MenuItem item) {
    setState(() {
      final existingIndex =
          _selectedItems.indexWhere((i) => i.menuItemId == item.id);
      if (existingIndex != -1) {
        final existingItem = _selectedItems[existingIndex];
        _selectedItems[existingIndex] = existingItem.copyWith(
          quantity: existingItem.quantity + 1,
        );
      } else {
        _selectedItems.add(OrderItem.create(
          menuItem: item,
          quantity: 1,
        ));
      }
    });
  }

  void _decreaseQuantity(MenuItem item) {
    setState(() {
      final existingIndex =
          _selectedItems.indexWhere((i) => i.menuItemId == item.id);
      if (existingIndex != -1) {
        final existingItem = _selectedItems[existingIndex];
        if (existingItem.quantity > 1) {
          _selectedItems[existingIndex] = existingItem.copyWith(
            quantity: existingItem.quantity - 1,
          );
        } else {
          _selectedItems.removeAt(existingIndex);
        }
      }
    });
  }

  int _getItemQuantity(String itemId) {
    final item = _selectedItems.firstWhere(
      (i) => i.menuItemId == itemId,
      orElse: () => OrderItem.create(
        menuItem:
            MenuItem.create(name: '', price: 0, category: ItemCategory.drink),
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  double _getTotalCost() {
    return _selectedItems.fold(0.0, (sum, item) => sum + item.totalCost);
  }

  void _submitOrder() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final order = Order.create(
        hostessId: '', // No hostess for regular orders
        items: _selectedItems,
      );

      Navigator.of(context).pop(order);
    }
  }

  Color _getCategoryColor(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Colors.blue[100]!;
      case ItemCategory.food:
        return Colors.orange[100]!;
      case ItemCategory.service:
        return Colors.indigo[100]!;
      case ItemCategory.hostessTime:
        return Colors.purple[100]!;
      case ItemCategory.hostessDrink:
        return Colors.pink[100]!;
      case ItemCategory.hostessTip:
        return Colors.green[100]!;
    }
  }

  IconData _getCategoryIcon(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Icons.local_bar;
      case ItemCategory.food:
        return Icons.restaurant;
      case ItemCategory.service:
        return Icons.person;
      case ItemCategory.hostessTime:
        return Icons.access_time;
      case ItemCategory.hostessDrink:
        return Icons.local_bar;
      case ItemCategory.hostessTip:
        return Icons.tips_and_updates;
    }
  }
}
