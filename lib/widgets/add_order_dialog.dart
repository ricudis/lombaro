import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Dialog for adding new orders to the active visit
class AddOrderDialog extends StatefulWidget {
  final List<MenuItem> menuItems;
  final List<Waitress> waitresses;
  final String currentWaitressId;

  const AddOrderDialog({
    super.key,
    required this.menuItems,
    required this.waitresses,
    required this.currentWaitressId,
  });

  @override
  State<AddOrderDialog> createState() => _AddOrderDialogState();
}

class _AddOrderDialogState extends State<AddOrderDialog> {
  final Map<String, int> _selectedItems = {};
  String _selectedWaitressId = '';
  ItemCategory _selectedCategory = ItemCategory.drink;

  @override
  void initState() {
    super.initState();
    _selectedWaitressId = widget.currentWaitressId;
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = widget.menuItems
        .where((item) => item.category == _selectedCategory)
        .toList();

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Order',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Waitress selection
            DropdownButtonFormField<String>(
              value: _selectedWaitressId,
              decoration: const InputDecoration(
                labelText: 'Waitress',
                border: OutlineInputBorder(),
              ),
              items: widget.waitresses.map((waitress) {
                return DropdownMenuItem(
                  value: waitress.id,
                  child: Text(waitress.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedWaitressId = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Category tabs
            Row(
              children: ItemCategory.values.map((category) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedCategory == category
                            ? Theme.of(context).primaryColor
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        Formatters.getCategoryName(category.name),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedCategory == category
                              ? Colors.white
                              : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Menu items
            Expanded(
              child: filteredItems.isEmpty
                  ? const Center(
                      child: Text('No items in this category'),
                    )
                  : ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        final quantity = _selectedItems[item.id] ?? 0;

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getCategoryColor(item.category),
                              child: Text(
                                Formatters.getCategoryIcon(item.category.name),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(child: Text(item.name)),
                                if (item.isFavorite)
                                  const Icon(
                                    Icons.favorite,
                                    color: Colors.red,
                                    size: 16,
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              Formatters.formatCurrency(item.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: quantity > 0
                                      ? () {
                                          setState(() {
                                            if (quantity == 1) {
                                              _selectedItems.remove(item.id);
                                            } else {
                                              _selectedItems[item.id] = quantity - 1;
                                            }
                                          });
                                        }
                                      : null,
                                ),
                                Text(
                                  quantity.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () {
                                    setState(() {
                                      _selectedItems[item.id] = quantity + 1;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),

            // Total and buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${Formatters.formatCurrency(_calculateTotal())}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _selectedItems.isNotEmpty
                          ? () => _addOrder(context)
                          : null,
                      child: const Text('Add Order'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTotal() {
    double total = 0;
    for (final entry in _selectedItems.entries) {
      final item = widget.menuItems.firstWhere((item) => item.id == entry.key);
      total += item.price * entry.value;
    }
    return total;
  }

  void _addOrder(BuildContext context) {
    final orderItems = <OrderItem>[];
    
    for (final entry in _selectedItems.entries) {
      final item = widget.menuItems.firstWhere((item) => item.id == entry.key);
      orderItems.add(OrderItem.create(
        menuItem: item,
        quantity: entry.value,
      ));
    }

    Navigator.of(context).pop({
      'items': orderItems,
      'waitressId': _selectedWaitressId,
    });
  }

  Color _getCategoryColor(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Colors.blue[100]!;
      case ItemCategory.food:
        return Colors.orange[100]!;
      case ItemCategory.service:
        return Colors.indigo[100]!;
    }
  }
} 