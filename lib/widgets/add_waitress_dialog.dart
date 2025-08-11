import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/models.dart';

/// Dialog for adding waitresses to a pub
class AddWaitressDialog extends StatefulWidget {
  final Pub pub;
  final List<Waitress> allWaitresses;

  const AddWaitressDialog({
    super.key,
    required this.pub,
    required this.allWaitresses,
  });

  @override
  State<AddWaitressDialog> createState() => _AddWaitressDialogState();
}

class _AddWaitressDialogState extends State<AddWaitressDialog> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isCreatingNew = true;
  String? _selectedWaitressId;

  @override
  Widget build(BuildContext context) {
    // Get waitresses not already assigned to this pub
    final availableWaitresses = widget.allWaitresses
        .where((w) => !w.pubIds.contains(widget.pub.id))
        .toList();

    return AlertDialog(
      title: const Text('Add Waitress to Pub'),
      content: SizedBox(
        width: 400,
        height: 500, // Fixed height to prevent overflow
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle between creating new or linking existing
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('New Waitress'),
                      icon: Icon(Icons.person_add),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Link Existing'),
                      icon: Icon(Icons.link),
                    ),
                  ],
                  selected: {_isCreatingNew},
                  onSelectionChanged: (Set<bool> newSelection) {
                    setState(() {
                      _isCreatingNew = newSelection.first;
                      _selectedWaitressId = null;
                    });
                  },
                ),
                const SizedBox(height: 20),

                if (_isCreatingNew) ...[
                  // New waitress form
                  FormBuilderTextField(
                    name: 'name',
                    decoration: const InputDecoration(
                      labelText: 'Waitress Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                      FormBuilderValidators.minLength(2),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue[700]),
                              const SizedBox(width: 8),
                              Text(
                                'Pricing Information',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'This pub uses the following rates:',
                            style: TextStyle(color: Colors.blue),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '• Hourly Rate: \$${widget.pub.hourlyRate}',
                            style: TextStyle(color: Colors.blue[700]),
                          ),
                          Text(
                            '• Drink Price: \$${widget.pub.drinkPrice}',
                            style: TextStyle(color: Colors.blue[700]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // Link existing waitress
                  if (availableWaitresses.isEmpty) ...[
                    const Card(
                      color: Colors.orange,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.info, color: Colors.white),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'All waitresses are already assigned to this pub',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    FormBuilderDropdown<String>(
                      name: 'waitressId',
                      decoration: const InputDecoration(
                        labelText: 'Select Waitress',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                                          items: availableWaitresses.map((waitress) {
                      return DropdownMenuItem(
                        value: waitress.id,
                        child: Text(
                          '${waitress.name}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                      validator: FormBuilderValidators.required(),
                      onChanged: (value) {
                        setState(() {
                          _selectedWaitressId = value;
                        });
                      },
                    ),
                  ],
                ],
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
          onPressed: _canSubmit(availableWaitresses) ? _submitForm : null,
          child: const Text('Add Waitress'),
        ),
      ],
    );
  }

  bool _canSubmit(List<Waitress> availableWaitresses) {
    if (_isCreatingNew) {
      return true; // Form validation will handle required fields
    } else {
      return availableWaitresses.isNotEmpty && _selectedWaitressId != null;
    }
  }

  void _submitForm() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;

      if (_isCreatingNew) {
        // Create new waitress
        final newWaitress = Waitress.create(
          name: formData['name'],
          pubIds: [widget.pub.id],
        );

        Navigator.of(context).pop({
          'action': 'create',
          'waitress': newWaitress,
        });
      } else {
        // Link existing waitress
        final selectedWaitress =
            widget.allWaitresses.firstWhere((w) => w.id == _selectedWaitressId);

        final updatedWaitress = selectedWaitress.copyWith(
          pubIds: [...selectedWaitress.pubIds, widget.pub.id],
        );

        Navigator.of(context).pop({
          'action': 'link',
          'waitress': updatedWaitress,
        });
      }
    }
  }
}
