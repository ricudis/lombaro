import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/add_personal_tip_dialog.dart';
import '../widgets/hostess_image_picker.dart';

/// Screen for displaying and editing hostess details
class HostessDetailScreen extends ConsumerStatefulWidget {
  final Hostess hostess;

  const HostessDetailScreen({
    super.key,
    required this.hostess,
  });

  @override
  ConsumerState<HostessDetailScreen> createState() =>
      _HostessDetailScreenState();
}

class _HostessDetailScreenState extends ConsumerState<HostessDetailScreen> {
  late TextEditingController _nameController;
  late TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hostess.name);
    _contactController = TextEditingController(text: widget.hostess.contact);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer(
          builder: (context, ref, child) {
            final provider = ref.watch(appProvider);
            final currentHostess = provider.hostesses.firstWhere(
              (h) => h.id == widget.hostess.id,
            );
            return Text(currentHostess.name);
          },
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditDialog(context, ref),
            tooltip: 'Edit Hostess',
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final provider = ref.watch(appProvider);
          // Get the current hostess data from the provider
          final currentHostess = provider.hostesses.firstWhere(
            (h) => h.id == widget.hostess.id,
          );

          final pubs = provider.pubs
              .where((pub) => currentHostess.pubIds.contains(pub.id))
              .toList();
          final visits = provider.visits
              .where((visit) => visit.allHostessIds.contains(currentHostess.id))
              .toList();
          final personalTips =
              provider.getPersonalTipsForHostess(currentHostess.id);
          final totalPersonalTips =
              provider.getTotalPersonalTipsForHostess(currentHostess.id);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hostess info card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hostess image
                        if (currentHostess.imagePath != null)
                          Center(
                            child: Container(
                              width: 150,
                              height: 150,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(currentHostess.imagePath!),
                                  width: 150,
                                  height: 150,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 150,
                                      height: 150,
                                      color: Colors.grey[200],
                                      child: const Icon(
                                        Icons.person,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),

                        Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.indigo[100],
                              child: Text(
                                currentHostess.name.isNotEmpty
                                    ? currentHostess.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: Colors.indigo,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentHostess.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (currentHostess.contact.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      currentHostess.contact,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Pubs section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.business, color: Colors.indigo),
                            const SizedBox(width: 8),
                            const Text(
                              'Pubs',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${pubs.length} pub${pubs.length == 1 ? '' : 's'}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (pubs.isEmpty)
                          Text(
                            'Not assigned to any pub',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        else
                          ...pubs.map((pub) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.location_on,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(pub.name),
                                    ),
                                    Text(
                                      pub.address,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Visit history section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.history, color: Colors.indigo),
                            const SizedBox(width: 8),
                            const Text(
                              'Visit History',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${visits.length} visit${visits.length == 1 ? '' : 's'}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (visits.isEmpty)
                          Text(
                            'No visits yet',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        else
                          ...visits.take(5).map((visit) {
                            final pub = provider.pubs
                                .firstWhere((p) => p.id == visit.pubId);
                            final duration =
                                visit.getHostessDuration(widget.hostess.id);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time,
                                      size: 16, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          pub.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w500),
                                        ),
                                        Text(
                                          Formatters.formatDateTime(
                                              visit.startTime),
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.formatDuration(duration),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        if (visits.length > 5)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '... and ${visits.length - 5} more visits',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Personal tips section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.card_giftcard,
                                color: Colors.indigo),
                            const SizedBox(width: 8),
                            const Text(
                              'Personal Tips',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              Formatters.formatCurrency(totalPersonalTips),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _showAddPersonalTipDialog(
                                    context, currentHostess, provider),
                                icon: const Icon(Icons.card_giftcard),
                                label: const Text('Give Personal Tip'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (personalTips.isEmpty)
                          Text(
                            'No personal tips yet',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        else
                          ...personalTips.take(5).map((tip) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  const Icon(Icons.attach_money,
                                      size: 16, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          Formatters.formatCurrency(tip.amount),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.green,
                                          ),
                                        ),
                                        if (tip.note.isNotEmpty)
                                          Text(
                                            tip.note,
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.formatDateTime(tip.timestamp),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        if (personalTips.length > 5)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '... and ${personalTips.length - 5} more tips',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Hostess'),
        content: SizedBox(
          width: 400,
          child: _EditHostessDialogContent(
            hostess: widget.hostess,
            onSave: (name, contact, imagePath) {
              _saveChanges(context, name, contact, imagePath, ref);
            },
          ),
        ),
      ),
    );
  }

  void _saveChanges(BuildContext context, String name, String contact,
      String? imagePath, WidgetRef ref) {
    final provider = ref.watch(appProvider);
    final updatedHostess = widget.hostess.copyWith(
      name: name,
      contact: contact,
      imagePath: imagePath,
    );

    provider.updateHostess(updatedHostess).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hostess updated successfully')),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating hostess: $error')),
      );
    });
  }

  void _showAddPersonalTipDialog(
      BuildContext context, Hostess hostess, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AddPersonalTipDialog(hostess: hostess),
    ).then((personalTip) {
      if (personalTip != null) {
        provider.addPersonalTip(personalTip).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Personal tip of ${Formatters.formatCurrency(personalTip.amount)} given to ${hostess.name}')),
          );
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error giving personal tip: $error')),
          );
        });
      }
    });
  }
}

/// Widget for editing hostess details in a dialog
class _EditHostessDialogContent extends StatefulWidget {
  final Hostess hostess;
  final Function(String name, String contact, String? imagePath) onSave;

  const _EditHostessDialogContent({
    required this.hostess,
    required this.onSave,
  });

  @override
  State<_EditHostessDialogContent> createState() =>
      _EditHostessDialogContentState();
}

class _EditHostessDialogContentState extends State<_EditHostessDialogContent> {
  late TextEditingController _nameController;
  late TextEditingController _contactController;
  final _formKey = GlobalKey<FormState>();
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hostess.name);
    _contactController = TextEditingController(text: widget.hostess.contact);
    _imagePath = widget.hostess.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          const SizedBox(height: 24),

          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _contactController,
            decoration: const InputDecoration(
              labelText: 'Contact',
              border: OutlineInputBorder(),
              hintText: 'Phone number, email, etc.',
            ),
          ),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {
                    widget.onSave(
                      _nameController.text.trim(),
                      _contactController.text.trim(),
                      _imagePath,
                    );
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
