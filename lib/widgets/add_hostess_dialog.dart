import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/models.dart';
import 'hostess_image_picker.dart';

/// Dialog for adding hostesses to a pub
class AddHostessDialog extends StatefulWidget {
  final Pub pub;
  final List<Hostess> allHostesses;

  const AddHostessDialog({
    super.key,
    required this.pub,
    required this.allHostesses,
  });

  @override
  State<AddHostessDialog> createState() => _AddHostessDialogState();
}

class _AddHostessDialogState extends State<AddHostessDialog> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isCreatingNew = true;
  String? _imagePath;

  @override
  Widget build(BuildContext context) {
    // Get hostesses not already assigned to this pub
    final availableHostesses = widget.allHostesses
        .where((hostess) => !hostess.pubIds.contains(widget.pub.id))
        .toList();

    return AlertDialog(
      title: const Text('Add Hostess to Pub'),
      content: SizedBox(
        width: 400,
        height: 500,
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle between create new and link existing
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Create New'),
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
                    });
                  },
                ),
                const SizedBox(height: 24),

                if (_isCreatingNew) ...[
                  // Create new hostess
                  FormBuilderTextField(
                    name: 'name',
                    decoration: const InputDecoration(
                      labelText: 'Hostess Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                      FormBuilderValidators.minLength(2),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  FormBuilderTextField(
                    name: 'contact',
                    decoration: const InputDecoration(
                      labelText: 'Contact',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.contact_phone),
                      hintText: 'Phone number, email, etc.',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Hostess image picker
                  Center(
                    child: HostessImagePicker(
                      currentImagePath: _imagePath,
                      onImageChanged: (path) {
                        setState(() {
                          _imagePath = path;
                        });
                      },
                      size: 120,
                    ),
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
                            '• Minute Rate: \$${widget.pub.minuteRate.toStringAsFixed(3)}',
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
                  const SizedBox(height: 16),
                ] else ...[
                  // Link existing hostess
                  if (availableHostesses.isEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'No available hostesses to link',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    FormBuilderDropdown<String>(
                      name: 'hostessId',
                      decoration: const InputDecoration(
                        labelText: 'Select Hostess',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      items: availableHostesses.map((hostess) {
                        return DropdownMenuItem(
                          value: hostess.id,
                          child: Text(
                            hostess.name,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      validator: FormBuilderValidators.required(),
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
          onPressed: _saveHostess,
          child: const Text('Add Hostess'),
        ),
      ],
    );
  }

  void _saveHostess() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;

      if (_isCreatingNew) {
        // Create new hostess
        final newHostess = Hostess.create(
          name: formData['name'],
          contact: formData['contact'] ?? '',
          pubIds: [widget.pub.id],
          imagePath: _imagePath,
        );

        Navigator.of(context).pop({
          'action': 'create',
          'hostess': newHostess,
        });
      } else {
        // Link existing hostess
        final hostessId = formData['hostessId'] as String;
        final existingHostess = widget.allHostesses.firstWhere(
          (h) => h.id == hostessId,
        );

        final updatedHostess = existingHostess.copyWith(
          pubIds: [...existingHostess.pubIds, widget.pub.id],
        );

        Navigator.of(context).pop({
          'action': 'link',
          'hostess': updatedHostess,
        });
      }
    }
  }
}
