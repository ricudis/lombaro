import 'package:flutter/material.dart';
import '../models/models.dart';

/// Dialog for selecting multiple waitresses for a visit
class SelectWaitressesDialog extends StatefulWidget {
  final List<Waitress> availableWaitresses;
  final Pub pub;

  const SelectWaitressesDialog({
    super.key,
    required this.availableWaitresses,
    required this.pub,
  });

  @override
  State<SelectWaitressesDialog> createState() => _SelectWaitressesDialogState();
}

class _SelectWaitressesDialogState extends State<SelectWaitressesDialog> {
  final Set<String> _selectedWaitressIds = {};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Waitresses for Visit'),
      content: SizedBox(
        width: 400,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose which waitresses will serve you during this visit:',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            
            // Pricing information
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pub rates: \$${widget.pub.hourlyRate}/hr, \$${widget.pub.drinkPrice}/drink',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Waitress selection
            Expanded(
              child: widget.availableWaitresses.isEmpty
                  ? const Center(
                      child: Text(
                        'No waitresses available at this pub',
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: widget.availableWaitresses.length,
                      itemBuilder: (context, index) {
                        final waitress = widget.availableWaitresses[index];
                        return CheckboxListTile(
                          value: _selectedWaitressIds.contains(waitress.id),
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedWaitressIds.add(waitress.id);
                              } else {
                                _selectedWaitressIds.remove(waitress.id);
                              }
                            });
                          },
                          title: Text(
                            waitress.name,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            'Tap to select for this visit',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                                                     secondary: CircleAvatar(
                             backgroundColor: Colors.indigo[100],
                             child: const Icon(
                               Icons.person,
                               color: Colors.indigo,
                             ),
                           ),
                        );
                      },
                    ),
            ),
            
            if (widget.availableWaitresses.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Selected: ${_selectedWaitressIds.length} waitress${_selectedWaitressIds.length == 1 ? '' : 'es'}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedWaitressIds.isNotEmpty
              ? () => Navigator.of(context).pop(_selectedWaitressIds.toList())
              : null,
          child: const Text('Start Visit'),
        ),
      ],
    );
  }
}
