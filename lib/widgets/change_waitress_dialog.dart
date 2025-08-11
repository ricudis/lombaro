import 'package:flutter/material.dart';
import '../models/models.dart';

/// Dialog for changing waitress during an active visit
class ChangeWaitressDialog extends StatefulWidget {
  final List<Waitress> availableWaitresses;
  final String currentWaitressId;
  final Pub pub;

  const ChangeWaitressDialog({
    super.key,
    required this.availableWaitresses,
    required this.currentWaitressId,
    required this.pub,
  });

  @override
  State<ChangeWaitressDialog> createState() => _ChangeWaitressDialogState();
}

class _ChangeWaitressDialogState extends State<ChangeWaitressDialog> {
  String _selectedWaitressId = '';

  @override
  void initState() {
    super.initState();
    _selectedWaitressId = widget.currentWaitressId;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Waitress'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select a new waitress for your visit:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ...widget.availableWaitresses.map((waitress) {
              return RadioListTile<String>(
                value: waitress.id,
                groupValue: _selectedWaitressId,
                title: Text(waitress.name),
                subtitle: Text(
                  'Hourly: \$${widget.pub.hourlyRate.toStringAsFixed(2)} • Drink: \$${widget.pub.drinkPrice.toStringAsFixed(2)}',
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedWaitressId = value!;
                  });
                },
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedWaitressId != widget.currentWaitressId
              ? () => Navigator.of(context).pop(_selectedWaitressId)
              : null,
          child: const Text('Change'),
        ),
      ],
    );
  }
} 