import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Dialog for creating or editing pubs
class PubFormDialog extends StatefulWidget {
  final Pub? pub;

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
  final List<String> _hostessIds = [];

  @override
  void initState() {
    super.initState();
    if (widget.pub != null) {
      _menuItems.addAll(widget.pub!.menuItems);
      _hostessIds.addAll(widget.pub!.hostessIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.pub == null ? 'Add New Pub' : 'Edit Pub'),
      content: SizedBox(
        width: 500,
        height: 600,
        child: FormBuilder(
          key: _formKey,
          initialValue: {
            'name': widget.pub?.name ?? '',
            'address': widget.pub?.address ?? '',
            'hourlyRate': widget.pub?.hourlyRate.toString() ?? '15.0',
            'drinkPrice': widget.pub?.drinkPrice.toString() ?? '8.0',
          },
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormBuilderTextField(
                  name: 'name',
                  decoration: const InputDecoration(
                    labelText: 'Pub Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(
                        errorText: 'Pub name is required'),
                    FormBuilderValidators.minLength(2),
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
                const Text(
                  'Menu Items',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (_menuItems.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'No menu items added yet',
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                else
                  ..._menuItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getCategoryColor(item.category),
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
                              onPressed: () => _editMenuItem(index),
                              icon: const Icon(Icons.edit),
                              iconSize: 20,
                            ),
                            IconButton(
                              onPressed: () => _removeMenuItem(index),
                              icon: const Icon(Icons.delete),
                              iconSize: 20,
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: _showAddMenuItemDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Menu Item'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                // Hostesses section
                const Text(
                  'Hostesses',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (_hostessIds.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'No hostesses assigned yet',
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                else
                  ...List.generate(_hostessIds.length, (index) {
                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.indigo,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text('Hostess ${index + 1}'),
                      subtitle: const Text('Will be assigned during setup'),
                      trailing: IconButton(
                        onPressed: () => _removeHostess(index),
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.red,
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: _showAddHostessDialog,
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add Hostess'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _savePub,
          child: Text(widget.pub == null ? 'Create Pub' : 'Update Pub'),
        ),
      ],
    );
  }

  void _showAddMenuItemDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Menu Item'),
        content: SizedBox(
          width: 400,
          child: FormBuilder(
            key: GlobalKey<FormBuilderState>(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormBuilderTextField(
                  name: 'name',
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 16),
                FormBuilderTextField(
                  name: 'price',
                  decoration: const InputDecoration(
                    labelText: 'Price (\$)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.numeric(),
                    FormBuilderValidators.min(0),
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
                      child: Text(category.name),
                    );
                  }).toList(),
                  validator: FormBuilderValidators.required(),
                ),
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
            onPressed: () {
              // This would typically save the menu item
              // For now, we'll just close the dialog
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editMenuItem(int index) {
    // This would typically show an edit dialog
    // For now, we'll just show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit menu item functionality coming soon')),
    );
  }

  void _removeMenuItem(int index) {
    setState(() {
      _menuItems.removeAt(index);
    });
  }

  void _showAddHostessDialog() {
    // This would typically show a dialog to add hostesses
    // For now, we'll just add a placeholder
    setState(() {
      _hostessIds.add('hostess_${_hostessIds.length + 1}');
    });
  }

  void _removeHostess(int index) {
    setState(() {
      _hostessIds.removeAt(index);
    });
  }

  void _savePub() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;

      final pub = widget.pub?.copyWith(
            name: formData['name'],
            address: formData['address'],
            hourlyRate: double.parse(formData['hourlyRate']),
            drinkPrice: double.parse(formData['drinkPrice']),
            menuItems: _menuItems,
            hostessIds: _hostessIds,
          ) ??
          Pub.create(
            name: formData['name'],
            address: formData['address'],
            hourlyRate: double.parse(formData['hourlyRate']),
            drinkPrice: double.parse(formData['drinkPrice']),
            menuItems: _menuItems,
            hostessIds: _hostessIds,
          );

      Navigator.of(context).pop(pub);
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
