import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/pub_form_dialog.dart';
import '../widgets/select_hostesses_dialog.dart';
import 'pub_detail_screen.dart';
import 'active_visit_screen.dart';

/// Main home screen showing pubs and active visit status
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize the provider when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('CurFlut - Pub Bill Manager'),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            actions: [
              if (provider.hasActiveVisit)
                IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ActiveVisitScreen(),
                      ),
                    );
                  },
                  tooltip: 'Continue Active Visit',
                ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _resetToDefaultData(context, provider),
                tooltip: 'Reset to Default Data',
              ),
            ],
          ),
          body: provider.pubs.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.pubs.length,
                  itemBuilder: (context, index) {
                    final pub = provider.pubs[index];
                    return _buildPubCard(context, pub, provider);
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddPubDialog(context, provider),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildPubCard(BuildContext context, Pub pub, AppProvider provider) {
    final totalSpent = provider.getTotalSpentAtPub(pub.id);
    final visitCount = provider.getVisitsForPub(pub.id).length;
    final hostessCount = pub.hostessIds.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PubDetailScreen(pub: pub),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pub.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          pub.address,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (provider.hasActiveVisit &&
                      provider.activeVisit?.pubId == pub.id)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'ACTIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatItem(
                    Icons.people,
                    '$hostessCount hostess${hostessCount == 1 ? '' : 'es'}',
                  ),
                  const SizedBox(width: 16),
                  _buildStatItem(
                    Icons.receipt,
                    '$visitCount visit${visitCount == 1 ? '' : 's'}',
                  ),
                  const SizedBox(width: 16),
                  _buildStatItem(
                    Icons.attach_money,
                    Formatters.formatCurrency(totalSpent),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.hasActiveVisit
                          ? null
                          : () => _showStartVisitDialog(context, pub, provider),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start Visit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => PubDetailScreen(pub: pub),
                          ),
                        );
                      },
                      icon: const Icon(Icons.info),
                      label: const Text('Details'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _showAddPubDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => const PubFormDialog(),
    ).then((pub) {
      if (pub != null) {
        provider.addPub(pub).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding pub: $error')),
          );
        });
      }
    });
  }

  void _showStartVisitDialog(
    BuildContext context,
    Pub pub,
    AppProvider provider,
  ) {
    final hostesses = provider.getHostessesForPub(pub.id);

    if (hostesses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'No hostesses available at this pub. Please add hostesses first.'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => SelectHostessesDialog(
        availableHostesses: hostesses,
        pub: pub,
      ),
    ).then((selectedHostessIds) {
      if (selectedHostessIds != null) {
        provider.startVisit(pub.id, selectedHostessIds).then((_) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ActiveVisitScreen(),
            ),
          );
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error starting visit: $error')),
          );
        });
      }
    });
  }

  void _resetToDefaultData(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Default Data'),
        content: const Text(
          'This will clear all current data and reload the default demo data. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              provider.resetToDefaultData().then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Data reset successfully! Default demo data loaded.'),
                  ),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error resetting data: $error')),
                );
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
