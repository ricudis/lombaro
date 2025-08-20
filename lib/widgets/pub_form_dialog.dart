import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/models.dart';
import 'pub_image_picker.dart';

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
  String? _imagePath;
  bool _useTieredPricing = false;

  @override
  void initState() {
    super.initState();
    if (widget.pub != null) {
      _imagePath = widget.pub!.imagePath;
      _useTieredPricing = widget.pub!.usesTieredPricing;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.pub == null ? 'Add New Pub' : 'Edit Pub'),
      content: SizedBox(
        width: 500,
        height: 700, // Increased height for tiered pricing fields
        child: FormBuilder(
          key: _formKey,
          initialValue: {
            'name': widget.pub?.name ?? '',
            'address': widget.pub?.address ?? '',
            'hourlyRate': widget.pub?.hourlyRate.toString() ?? '15.0',
            'drinkPrice': widget.pub?.drinkPrice.toString() ?? '8.0',
            'initialMinutes': widget.pub?.initialMinutes.toString() ?? '30',
            'initialCost': widget.pub?.initialCost.toString() ?? '20.0',
            'subsequentRatePerMinute':
                widget.pub?.subsequentRatePerMinute.toString() ?? '0.5',
          },
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pub image picker
                Center(
                  child: PubImagePicker(
                    currentImagePath: _imagePath,
                    onImageChanged: (path) {
                      setState(() {
                        _imagePath = path;
                      });
                    },
                    size: 150,
                  ),
                ),
                const SizedBox(height: 24),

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

                // Tiered Pricing Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.layers, color: Colors.indigo),
                            const SizedBox(width: 8),
                            const Text(
                              'Tiered Hostess Pricing',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Switch(
                              value: _useTieredPricing,
                              onChanged: (value) {
                                setState(() {
                                  _useTieredPricing = value;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enable tiered pricing: First X minutes cost \$Y, then \$Z per minute',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        if (_useTieredPricing) ...[
                          const SizedBox(height: 16),
                          FormBuilderTextField(
                            name: 'initialMinutes',
                            decoration: const InputDecoration(
                              labelText: 'Initial Minutes',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.access_time),
                              helperText:
                                  'Number of minutes included in initial cost',
                            ),
                            keyboardType: TextInputType.number,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                  errorText: 'Initial minutes is required'),
                              FormBuilderValidators.numeric(),
                              FormBuilderValidators.min(1),
                            ]),
                          ),
                          const SizedBox(height: 16),
                          FormBuilderTextField(
                            name: 'initialCost',
                            decoration: const InputDecoration(
                              labelText: 'Initial Cost (\$)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money),
                              helperText: 'Fixed cost for the initial period',
                            ),
                            keyboardType: TextInputType.number,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                  errorText: 'Initial cost is required'),
                              FormBuilderValidators.numeric(),
                              FormBuilderValidators.min(0),
                            ]),
                          ),
                          const SizedBox(height: 16),
                          FormBuilderTextField(
                            name: 'subsequentRatePerMinute',
                            decoration: const InputDecoration(
                              labelText: 'Subsequent Rate per Minute (\$)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.trending_up),
                              helperText:
                                  'Rate per minute after initial period',
                            ),
                            keyboardType: TextInputType.number,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                  errorText: 'Subsequent rate is required'),
                              FormBuilderValidators.numeric(),
                              FormBuilderValidators.min(0),
                            ]),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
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

  void _savePub() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;

      final pub = widget.pub?.copyWith(
            name: formData['name'],
            address: formData['address'],
            hourlyRate: double.parse(formData['hourlyRate']),
            drinkPrice: double.parse(formData['drinkPrice']),
            imagePath: _imagePath,
            initialMinutes:
                _useTieredPricing ? int.parse(formData['initialMinutes']) : 0,
            initialCost:
                _useTieredPricing ? double.parse(formData['initialCost']) : 0.0,
            subsequentRatePerMinute: _useTieredPricing
                ? double.parse(formData['subsequentRatePerMinute'])
                : 0.0,
          ) ??
          Pub.create(
            name: formData['name'],
            address: formData['address'],
            hourlyRate: double.parse(formData['hourlyRate']),
            drinkPrice: double.parse(formData['drinkPrice']),
            imagePath: _imagePath,
            initialMinutes:
                _useTieredPricing ? int.parse(formData['initialMinutes']) : 0,
            initialCost:
                _useTieredPricing ? double.parse(formData['initialCost']) : 0.0,
            subsequentRatePerMinute: _useTieredPricing
                ? double.parse(formData['subsequentRatePerMinute'])
                : 0.0,
          );

      Navigator.of(context).pop(pub);
    }
  }
}
