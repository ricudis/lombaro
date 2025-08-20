import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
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
  final List<OrderItem> _customItems = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Order'),
      content: SizedBox(
        width: 500,
        height: 700, // Increased height to accommodate custom items section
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

              // Custom items section
              const Divider(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Add Custom Item:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: _addCustomItem,
                        icon: const Icon(Icons.add_circle),
                        tooltip: 'Add custom item',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Custom items list
                  if (_customItems.isNotEmpty) ...[
                    Container(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _customItems.length,
                        itemBuilder: (context, index) {
                          final customItem = _customItems[index];
                          return Card(
                            color: Colors.amber[50],
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.amber[100],
                                child: const Icon(
                                  Icons.add_shopping_cart,
                                  color: Colors.amber,
                                ),
                              ),
                              title: Text(customItem.name),
                              subtitle: Text(
                                '${Formatters.formatCurrency(customItem.price)} • Custom Item',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        _decreaseCustomItemQuantity(index),
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text(
                                    '${customItem.quantity}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _increaseCustomItemQuantity(index),
                                    icon: const Icon(Icons.add),
                                  ),
                                  IconButton(
                                    onPressed: () => _removeCustomItem(index),
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),

              // Selected items summary
              if (_selectedItems.isNotEmpty || _customItems.isNotEmpty) ...[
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
                      ..._customItems.map((item) {
                        return Text(
                          '${item.name} x${item.quantity} - ${Formatters.formatCurrency(item.totalCost)} (Custom)',
                          style: const TextStyle(fontStyle: FontStyle.italic),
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
          onPressed: (_selectedItems.isNotEmpty || _customItems.isNotEmpty)
              ? () => _submitOrder()
              : null,
          child: const Text('Add Order'),
        ),
      ],
    );
  }

  void _addCustomItem() {
    showDialog(
      context: context,
      builder: (context) => _CustomItemDialog(
        onAdd: (name, price, category, quantity) {
          setState(() {
            final customMenuItem = MenuItem.create(
              name: name,
              price: price,
              category: category,
            );
            _customItems.add(OrderItem.create(
              menuItem: customMenuItem,
              quantity: quantity,
            ));
          });
        },
      ),
    );
  }

  void _increaseCustomItemQuantity(int index) {
    setState(() {
      final item = _customItems[index];
      _customItems[index] = item.copyWith(quantity: item.quantity + 1);
    });
  }

  void _decreaseCustomItemQuantity(int index) {
    setState(() {
      final item = _customItems[index];
      if (item.quantity > 1) {
        _customItems[index] = item.copyWith(quantity: item.quantity - 1);
      } else {
        _customItems.removeAt(index);
      }
    });
  }

  void _removeCustomItem(int index) {
    setState(() {
      _customItems.removeAt(index);
    });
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
    final menuItemsCost =
        _selectedItems.fold(0.0, (sum, item) => sum + item.totalCost);
    final customItemsCost =
        _customItems.fold(0.0, (sum, item) => sum + item.totalCost);
    return menuItemsCost + customItemsCost;
  }

  void _submitOrder() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final allItems = [..._selectedItems, ..._customItems];
      final order = Order.create(
        hostessId: '', // No hostess for regular orders
        items: allItems,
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

/// Dialog for adding custom items
class _CustomItemDialog extends StatefulWidget {
  final Function(String name, double price, ItemCategory category, int quantity)
      onAdd;

  const _CustomItemDialog({required this.onAdd});

  @override
  State<_CustomItemDialog> createState() => _CustomItemDialogState();
}

class _CustomItemDialogState extends State<_CustomItemDialog> {
  final _formKey = GlobalKey<FormBuilderState>();
  ItemCategory _selectedCategory = ItemCategory.drink;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Custom Item'),
      content: FormBuilder(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FormBuilderTextField(
              name: 'name',
              decoration: const InputDecoration(
                labelText: 'Item Name',
                hintText: 'Enter item name',
              ),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: 'Name is required'),
              ]),
            ),
            const SizedBox(height: 16),
            FormBuilderTextField(
              name: 'price',
              decoration: const InputDecoration(
                labelText: 'Price',
                hintText: '0.00',
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: 'Price is required'),
                FormBuilderValidators.numeric(errorText: 'Must be a number'),
                FormBuilderValidators.min(0,
                    errorText: 'Price must be positive'),
              ]),
            ),
            const SizedBox(height: 16),
            FormBuilderDropdown<ItemCategory>(
              name: 'category',
              decoration: const InputDecoration(
                labelText: 'Category',
              ),
              items: ItemCategory.values
                  .where((category) =>
                      category != ItemCategory.hostessTime &&
                      category != ItemCategory.hostessDrink &&
                      category != ItemCategory.hostessTip)
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.name),
                      ))
                  .toList(),
              initialValue: _selectedCategory,
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value ?? ItemCategory.drink;
                });
              },
            ),
            const SizedBox(height: 16),
            FormBuilderTextField(
              name: 'quantity',
              decoration: const InputDecoration(
                labelText: 'Quantity',
                hintText: '1',
              ),
              keyboardType: TextInputType.number,
              initialValue: '1',
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(
                    errorText: 'Quantity is required'),
                FormBuilderValidators.numeric(errorText: 'Must be a number'),
                FormBuilderValidators.min(1,
                    errorText: 'Quantity must be at least 1'),
              ]),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.saveAndValidate() ?? false) {
              final formData = _formKey.currentState!.value;
              final name = formData['name'] as String;
              final price = double.parse(formData['price'] as String);
              final quantity = int.parse(formData['quantity'] as String);

              widget.onAdd(name, price, _selectedCategory, quantity);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Add Item'),
        ),
      ],
    );
  }
}
