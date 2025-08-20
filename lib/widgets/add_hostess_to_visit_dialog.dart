import 'package:flutter/material.dart';
import '../models/models.dart';

/// Dialog for adding a hostess to an active visit
class AddHostessToVisitDialog extends StatefulWidget {
  final List<Hostess> availableHostesses;
  final List<String> assignedHostessIds;
  final Pub pub;

  const AddHostessToVisitDialog({
    super.key,
    required this.availableHostesses,
    required this.assignedHostessIds,
    required this.pub,
  });

  @override
  State<AddHostessToVisitDialog> createState() =>
      _AddHostessToVisitDialogState();
}

class _AddHostessToVisitDialogState extends State<AddHostessToVisitDialog> {
  String? _selectedHostessId;

  @override
  Widget build(BuildContext context) {
    // Filter out already assigned hostesses
    final unassignedHostesses = widget.availableHostesses
        .where((h) => !widget.assignedHostessIds.contains(h.id))
        .toList();

    if (unassignedHostesses.isEmpty) {
      return AlertDialog(
        title: const Text('Add Hostess'),
        content: const Text(
          'All available hostesses are already assigned to this visit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('Add Hostess to Visit'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pub pricing info
            Card(
              color: Colors.indigo[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.pub.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Minute Rate:'),
                        Text(
                          '\$${widget.pub.minuteRate.toStringAsFixed(3)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Drink Price:'),
                        Text(
                          '\$${widget.pub.drinkPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Hostess selection
            const Text(
              'Select Hostess:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedHostessId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Hostess',
              ),
              items: unassignedHostesses.map((hostess) {
                return DropdownMenuItem(
                  value: hostess.id,
                  child: Text(hostess.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedHostessId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a hostess';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Info text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'The hostess will be assigned to this visit and their time will be tracked for billing purposes.',
                      style: TextStyle(fontSize: 12, color: Colors.blue),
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
          onPressed: _selectedHostessId != null
              ? () {
                  Navigator.of(context).pop(_selectedHostessId);
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
          child: const Text('Add Hostess'),
        ),
      ],
    );
  }
}
