import 'package:flutter/material.dart';
import '../utils/formatters.dart';

/// Dialog for adding tips to the active visit
class AddTipDialog extends StatefulWidget {
  final double currentTip;

  const AddTipDialog({
    super.key,
    required this.currentTip,
  });

  @override
  State<AddTipDialog> createState() => _AddTipDialogState();
}

class _AddTipDialogState extends State<AddTipDialog> {
  final TextEditingController _tipController = TextEditingController();
  double _selectedTipAmount = 0.0;

  final List<double> _quickTipAmounts = [5.0, 10.0, 15.0, 20.0, 25.0];

  @override
  void initState() {
    super.initState();
    _tipController.text = widget.currentTip.toString();
  }

  @override
  void dispose() {
    _tipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Tip'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Current tip:',
            style: TextStyle(fontSize: 16),
          ),
          Text(
            Formatters.formatCurrency(widget.currentTip),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Quick tip buttons
          const Text(
            'Quick amounts:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _quickTipAmounts.map((amount) {
              return ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTipAmount = amount;
                    _tipController.text = amount.toString();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedTipAmount == amount
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                  foregroundColor: _selectedTipAmount == amount
                      ? Colors.white
                      : Colors.black,
                ),
                child: Text(Formatters.formatCurrency(amount)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          
          // Custom amount input
          TextField(
            controller: _tipController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Custom amount',
              border: OutlineInputBorder(),
              prefixText: '\$',
            ),
            onChanged: (value) {
              final amount = double.tryParse(value) ?? 0.0;
              setState(() {
                _selectedTipAmount = amount;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedTipAmount > 0
              ? () => Navigator.of(context).pop(_selectedTipAmount)
              : null,
          child: const Text('Add Tip'),
        ),
      ],
    );
  }
} 