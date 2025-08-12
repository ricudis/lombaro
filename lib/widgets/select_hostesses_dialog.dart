import 'package:flutter/material.dart';
import '../models/models.dart';

/// Dialog for selecting multiple hostesses for a visit
class SelectHostessesDialog extends StatefulWidget {
  final List<Hostess> availableHostesses;
  final Pub pub;

  const SelectHostessesDialog({
    super.key,
    required this.availableHostesses,
    required this.pub,
  });

  @override
  State<SelectHostessesDialog> createState() => _SelectHostessesDialogState();
}

class _SelectHostessesDialogState extends State<SelectHostessesDialog> {
  final Set<String> _selectedHostessIds = {};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Hostesses for Visit'),
      content: SizedBox(
        width: 400,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose which hostesses will serve you during this visit:',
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
            
            // Hostess selection
            Expanded(
              child: widget.availableHostesses.isEmpty
                  ? const Center(
                      child: Text(
                        'No hostesses available at this pub',
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: widget.availableHostesses.length,
                      itemBuilder: (context, index) {
                        final hostess = widget.availableHostesses[index];
                        return CheckboxListTile(
                          value: _selectedHostessIds.contains(hostess.id),
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedHostessIds.add(hostess.id);
                              } else {
                                _selectedHostessIds.remove(hostess.id);
                              }
                            });
                          },
                          title: Text(
                            hostess.name,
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
            
            if (widget.availableHostesses.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Selected: ${_selectedHostessIds.length} hostess${_selectedHostessIds.length == 1 ? '' : 'es'}',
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
          onPressed: _selectedHostessIds.isNotEmpty
              ? () => Navigator.of(context).pop(_selectedHostessIds.toList())
              : null,
          child: const Text('Start Visit'),
        ),
      ],
    );
  }
}
