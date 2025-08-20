import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/models.dart';

/// Dialog for adding a personal tip to a hostess
class AddPersonalTipDialog extends StatefulWidget {
  final Hostess hostess;

  const AddPersonalTipDialog({
    super.key,
    required this.hostess,
  });

  @override
  State<AddPersonalTipDialog> createState() => _AddPersonalTipDialogState();
}

class _AddPersonalTipDialogState extends State<AddPersonalTipDialog> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.card_giftcard, color: Colors.indigo),
          const SizedBox(width: 8),
          Text('Personal Tip for ${widget.hostess.name}'),
        ],
      ),
      content: FormBuilder(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FormBuilderTextField(
              name: 'amount',
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: 'Amount is required'),
                FormBuilderValidators.numeric(errorText: 'Must be a number'),
                FormBuilderValidators.min(0.01,
                    errorText: 'Amount must be greater than 0'),
              ]),
            ),
            const SizedBox(height: 16),
            FormBuilderTextField(
              name: 'note',
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
                hintText: 'Add a personal note...',
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: _submitForm,
          icon: const Icon(Icons.card_giftcard),
          label: const Text('Give Tip'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  void _submitForm() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;
      final amount = double.parse(formData['amount'] as String);
      final note = formData['note'] as String? ?? '';

      final personalTip = PersonalTip.create(
        hostessId: widget.hostess.id,
        amount: amount,
        note: note,
      );

      Navigator.of(context).pop(personalTip);
    }
  }
}
