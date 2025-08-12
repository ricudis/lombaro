import 'package:flutter/material.dart';
import '../models/models.dart';

/// Dialog for changing the current hostess during a visit
class ChangeHostessDialog extends StatefulWidget {
  final List<Hostess> availableHostesses;
  final String currentHostessId;
  final Pub pub;

  const ChangeHostessDialog({
    super.key,
    required this.availableHostesses,
    required this.currentHostessId,
    required this.pub,
  });

  @override
  State<ChangeHostessDialog> createState() => _ChangeHostessDialogState();
}

class _ChangeHostessDialogState extends State<ChangeHostessDialog> {
  String _selectedHostessId = '';

  @override
  void initState() {
    super.initState();
    _selectedHostessId = widget.currentHostessId;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Hostess'),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select a new hostess for this visit:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ...widget.availableHostesses.map((hostess) {
              return RadioListTile<String>(
                value: hostess.id,
                groupValue: _selectedHostessId,
                title: Text(hostess.name),
                subtitle: Text(
                  'Hourly: \$${widget.pub.hourlyRate.toStringAsFixed(2)} • Drink: \$${widget.pub.drinkPrice.toStringAsFixed(2)}',
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedHostessId = value!;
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
          onPressed: () => Navigator.of(context).pop(_selectedHostessId),
          child: const Text('Change'),
        ),
      ],
    );
  }
} 