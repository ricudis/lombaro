import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/models.dart';

/// Dialog for adding or editing pub information
class PubFormDialog extends StatefulWidget {
  final Pub? pub; // null for adding new pub, non-null for editing

  const PubFormDialog({
    super.key,
    this.pub,
  });

  @override
  State<PubFormDialog> createState() => _PubFormDialogState();
}

class _PubFormDialogState extends State<PubFormDialog> {
  final _formKey = GlobalKey<FormBuilderState>();
  final List<MenuItem> _menuItems = [];
  final List<String> _waitressIds = [];

  @override
  void initState() {
    super.initState();
    if (widget.pub != null) {
      _menuItems.addAll(widget.pub!.menuItems);
      _waitressIds.addAll(widget.pub!.waitressIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.pub == null ? 'Add New Pub' : 'Edit Pub',
                  style: const TextStyle(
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

            Expanded(
              child: FormBuilder(
                key: _formKey,
                initialValue: widget.pub != null
                    ? {
                        'name': widget.pub!.name,
                        'address': widget.pub!.address,
                        'hourlyRate': widget.pub!.hourlyRate.toString(),
                        'drinkPrice': widget.pub!.drinkPrice.toString(),
                      }
                    : {},
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Basic pub information
                      FormBuilderTextField(
                        name: 'name',
                        decoration: const InputDecoration(
                          labelText: 'Pub Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.store),
                        ),
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                              errorText: 'Pub name is required'),
                        ]),
                      ),
                      const SizedBox(height: 16),

                      FormBuilderTextField(
                        name: 'address',
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        maxLines: 2,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                              errorText: 'Address is required'),
                        ]),
                      ),
                      const SizedBox(height: 16),

                      FormBuilderTextField(
                        name: 'hourlyRate',
                        decoration: const InputDecoration(
                          labelText: 'Hourly Rate (\$)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.number,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                              errorText: 'Hourly rate is required'),
                          FormBuilderValidators.numeric(),
                          FormBuilderValidators.min(0),
                        ]),
                      ),
                      const SizedBox(height: 16),

                      FormBuilderTextField(
                        name: 'drinkPrice',
                        decoration: const InputDecoration(
                          labelText: 'Drink Price (\$)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.local_bar),
                        ),
                        keyboardType: TextInputType.number,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                              errorText: 'Drink price is required'),
                          FormBuilderValidators.numeric(),
                          FormBuilderValidators.min(0),
                        ]),
                      ),
                      const SizedBox(height: 24),

                      // Menu items section
                      _buildMenuItemsSection(),
                      const SizedBox(height: 24),

                      // Waitress assignment section
                      _buildWaitressSection(),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (widget.pub != null)
                  ElevatedButton.icon(
                    onPressed: () => _showDeleteConfirmation(context),
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete Pub'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  )
                else
                  const SizedBox.shrink(),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _savePub(context),
                      child:
                          Text(widget.pub == null ? 'Add Pub' : 'Save Changes'),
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

  Widget _buildMenuItemsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Menu Items',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddMenuItemDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_menuItems.isEmpty)
              const Center(
                child: Text(
                  'No menu items added yet',
                  style: TextStyle(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getCategoryColor(item.category),
                      child: Text(
                        _getCategoryIcon(item.category),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      '${_getCategoryName(item.category)} • ${_formatCurrency(item.price)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.isFavorite)
                          const Icon(Icons.favorite,
                              color: Colors.red, size: 16),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () =>
                              _showEditMenuItemDialog(context, index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeMenuItem(index),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaitressSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Assigned Waitresses',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showWaitressAssignmentDialog(context),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Assign Waitress'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_waitressIds.isEmpty)
              const Center(
                child: Text(
                  'No waitresses assigned yet',
                  style: TextStyle(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _waitressIds.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.indigo,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text('Waitress ${index + 1}'),
                    subtitle: Text('ID: ${_waitressIds[index]}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle),
                      onPressed: () => _removeWaitress(index),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAddMenuItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _MenuItemFormDialog(
        onSave: (menuItem) {
          setState(() {
            _menuItems.add(menuItem);
          });
        },
      ),
    );
  }

  void _showEditMenuItemDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) => _MenuItemFormDialog(
        menuItem: _menuItems[index],
        onSave: (menuItem) {
          setState(() {
            _menuItems[index] = menuItem;
          });
        },
      ),
    );
  }

  void _showWaitressAssignmentDialog(BuildContext context) {
    // This would typically show a list of available waitresses
    // For now, we'll just add a placeholder ID
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Waitress'),
        content: const Text(
            'Waitress assignment functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _waitressIds
                    .add('waitress_${DateTime.now().millisecondsSinceEpoch}');
              });
              Navigator.of(context).pop();
            },
            child: const Text('Add Placeholder'),
          ),
        ],
      ),
    );
  }

  void _removeMenuItem(int index) {
    setState(() {
      _menuItems.removeAt(index);
    });
  }

  void _removeWaitress(int index) {
    setState(() {
      _waitressIds.removeAt(index);
    });
  }

  void _savePub(BuildContext context) {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;

      final pub = widget.pub?.copyWith(
            name: formData['name'],
            address: formData['address'],
            hourlyRate: double.parse(formData['hourlyRate']),
            drinkPrice: double.parse(formData['drinkPrice']),
            menuItems: _menuItems,
            waitressIds: _waitressIds,
          ) ??
          Pub.create(
            name: formData['name'],
            address: formData['address'],
            hourlyRate: double.parse(formData['hourlyRate']),
            drinkPrice: double.parse(formData['drinkPrice']),
            menuItems: _menuItems,
            waitressIds: _waitressIds,
          );

      Navigator.of(context).pop({
        'action': widget.pub == null ? 'add' : 'edit',
        'pub': pub,
      });
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Pub'),
        content: Text(
            'Are you sure you want to delete "${widget.pub!.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop({
                'action': 'delete',
                'pub': widget.pub,
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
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
        return Colors.indigo[100]!;
    }
  }

  String _getCategoryIcon(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return '🍺';
      case ItemCategory.food:
        return '🍕';
      case ItemCategory.service:
        return '👩‍💼';
    }
  }

  String _getCategoryName(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return 'Drink';
      case ItemCategory.food:
        return 'Food';
      case ItemCategory.service:
        return 'Service';
    }
  }

  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }
}

/// Dialog for adding/editing menu items
class _MenuItemFormDialog extends StatefulWidget {
  final MenuItem? menuItem;
  final Function(MenuItem) onSave;

  const _MenuItemFormDialog({
    this.menuItem,
    required this.onSave,
  });

  @override
  State<_MenuItemFormDialog> createState() => _MenuItemFormDialogState();
}

class _MenuItemFormDialogState extends State<_MenuItemFormDialog> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.menuItem == null ? 'Add Menu Item' : 'Edit Menu Item'),
      content: FormBuilder(
        key: _formKey,
        initialValue: widget.menuItem != null
            ? {
                'name': widget.menuItem!.name,
                'price': widget.menuItem!.price.toString(),
                'category': widget.menuItem!.category.name,
                'isFavorite': widget.menuItem!.isFavorite,
              }
            : {
                'category': ItemCategory.drink.name,
                'isFavorite': false,
              },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FormBuilderTextField(
              name: 'name',
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(
                    errorText: 'Item name is required'),
              ]),
            ),
            const SizedBox(height: 16),
            FormBuilderTextField(
              name: 'price',
              decoration: const InputDecoration(
                labelText: 'Price',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: 'Price is required'),
                FormBuilderValidators.numeric(
                    errorText: 'Price must be a number'),
                (value) {
                  final price = double.tryParse(value ?? '');
                  if (price == null || price <= 0) {
                    return 'Price must be greater than 0';
                  }
                  return null;
                },
              ]),
            ),
            const SizedBox(height: 16),
            FormBuilderDropdown<ItemCategory>(
              name: 'category',
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: ItemCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(_getCategoryName(category)),
                );
              }).toList(),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(
                    errorText: 'Category is required'),
              ]),
            ),
            const SizedBox(height: 16),
            FormBuilderCheckbox(
              name: 'isFavorite',
              title: const Text('Mark as Favorite'),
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

              final menuItem = MenuItem.create(
                name: formData['name'],
                price: double.parse(formData['price']),
                category: formData['category'],
                isFavorite: formData['isFavorite'] ?? false,
              );

              widget.onSave(menuItem);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  String _getCategoryName(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return 'Drink';
      case ItemCategory.food:
        return 'Food';
      case ItemCategory.service:
        return 'Service';
    }
  }
}
