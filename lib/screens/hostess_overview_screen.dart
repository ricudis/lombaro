import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../widgets/add_hostess_dialog.dart';
import 'hostess_detail_screen.dart';

/// Screen for displaying all hostesses
class HostessOverviewScreen extends ConsumerWidget {
  const HostessOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hostesses'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddHostessDialog(context, ref),
            tooltip: 'Add Hostess',
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final provider = ref.watch(appProvider);
          final hostesses = provider.hostesses;

          if (hostesses.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No hostesses yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add your first hostess to get started',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: hostesses.length,
            itemBuilder: (context, index) {
              final hostess = hostesses[index];
              final pubs = provider.pubs
                  .where((pub) => hostess.pubIds.contains(pub.id))
                  .toList();

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  onTap: () => _navigateToHostessDetail(context, hostess),
                  leading: hostess.imagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            File(hostess.imagePath!),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return CircleAvatar(
                                backgroundColor: Colors.indigo[100],
                                child: Text(
                                  hostess.name.isNotEmpty
                                      ? hostess.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : CircleAvatar(
                          backgroundColor: Colors.indigo[100],
                          child: Text(
                            hostess.name.isNotEmpty
                                ? hostess.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.indigo,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                  title: Text(
                    hostess.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hostess.contact.isNotEmpty)
                        Text(
                          hostess.contact,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      if (pubs.isNotEmpty)
                        Text(
                          'Works at: ${pubs.map((p) => p.name).join(', ')}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        )
                      else
                        Text(
                          'Not assigned to any pub',
                          style: TextStyle(
                            color: Colors.orange[600],
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${pubs.length} pub${pubs.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _navigateToHostessDetail(BuildContext context, Hostess hostess) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HostessDetailScreen(hostess: hostess),
      ),
    );
  }

  void _showAddHostessDialog(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(appProvider);

    // Create a dummy pub for the dialog (since it requires a pub)
    final dummyPub = Pub.create(
      name: 'New Hostess',
      address: 'Temporary',
    );

    showDialog(
      context: context,
      builder: (context) => AddHostessDialog(
        pub: dummyPub,
        allHostesses: provider.hostesses,
      ),
    ).then((result) {
      if (result != null) {
        final action = result['action'] as String;
        final hostess = result['hostess'] as Hostess;

        switch (action) {
          case 'create':
            provider.addHostess(hostess).then((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${hostess.name} added successfully')),
              );
            }).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error adding hostess: $error')),
              );
            });
            break;
          case 'link':
            provider.updateHostess(hostess).then((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${hostess.name} linked successfully')),
              );
            }).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error linking hostess: $error')),
              );
            });
            break;
        }
      }
    });
  }
}
