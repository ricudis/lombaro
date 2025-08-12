import 'package:flutter/material.dart';
import '../models/models.dart';

/// Dialog for adding hostess drinks or tips
class AddHostessItemDialog extends StatefulWidget {
  final Hostess hostess;
  final ItemCategory itemType; // hostessDrink or hostessTip
  final Pub pub;

  const AddHostessItemDialog({
    super.key,
    required this.hostess,
    required this.itemType,
    required this.pub,
  });

  @override
  State<AddHostessItemDialog> createState() => _AddHostessItemDialogState();
}

class _AddHostessItemDialogState extends State<AddHostessItemDialog> {
  late double _amount;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    // Initialize amount with drink price for drinks, 0 for tips
    _amount = widget.itemType == ItemCategory.hostessDrink
        ? widget.pub.drinkPrice
        : 0.0;

    // Initialize controller with appropriate value
    _amountController = TextEditingController(
      text: widget.itemType == ItemCategory.hostessDrink
          ? widget.pub.drinkPrice.toString()
          : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDrink = widget.itemType == ItemCategory.hostessDrink;

    return AlertDialog(
      title: Text(isDrink ? 'Add Hostess Drink' : 'Add Hostess Tip'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hostess info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    widget.hostess.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Amount input
            Text(
              isDrink ? 'Drink Price:' : 'Tip Amount:',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: isDrink ? 'Price' : 'Amount',
                prefixIcon: const Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                setState(() {
                  _amount = double.tryParse(value) ?? 0.0;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an amount';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Info text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDrink ? Colors.pink[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDrink ? Colors.pink[200]! : Colors.green[200]!,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isDrink ? Icons.local_bar : Icons.tips_and_updates,
                    color: isDrink ? Colors.pink : Colors.green,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isDrink
                          ? 'This drink will be charged to the selected hostess.'
                          : 'This tip will be given to the selected hostess.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDrink ? Colors.pink : Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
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
          onPressed: _amount > 0
              ? () {
                  if (_formKey.currentState?.validate() ?? false) {
                    final menuItem = MenuItem.create(
                      name: isDrink ? 'Hostess Drink' : 'Hostess Tip',
                      price: _amount,
                      category: widget.itemType,
                    );

                    final order = Order.create(
                      hostessId: widget.hostess.id,
                      items: [
                        OrderItem.create(
                          menuItem: menuItem,
                          quantity: 1,
                        ),
                      ],
                    );

                    Navigator.of(context).pop(order);
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDrink ? Colors.pink : Colors.green,
            foregroundColor: Colors.white,
          ),
          child: Text(isDrink ? 'Add Drink' : 'Add Tip'),
        ),
      ],
    );
  }
}
