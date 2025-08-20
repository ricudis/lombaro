import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/pub_form_dialog.dart';
import '../widgets/theme_toggle_widget.dart';
import 'pub_detail_screen.dart';
import 'active_visit_screen.dart';
import 'hostess_overview_screen.dart';

/// Main home screen showing pubs and active visit status
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    // Initialize the provider when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // final provider = context.read<AppProvider>();
      final provider = ref.read(appProvider);
      await provider.initialize();

      // Check if there's an active visit and navigate to it (only once)
      if (provider.hasActiveVisit &&
          !provider.hasInitialNavigationToActiveVisit) {
        provider.markInitialNavigationToActiveVisitDone();
        // Use a small delay to ensure the navigation happens after the build
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ActiveVisitScreen(),
              ),
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<Pub> _getFilteredPubs(List<Pub> allPubs) {
    if (_searchQuery.isEmpty) {
      return allPubs;
    }

    return allPubs.where((pub) {
      return pub.name.toLowerCase().contains(_searchQuery) ||
          pub.address.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final provider = ref.watch(appProvider);
        final filteredPubs = _getFilteredPubs(provider.pubs);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Lombaro - Pub Bill Manager'),
            actions: [
              IconButton(
                icon: const Icon(Icons.people),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const HostessOverviewScreen(),
                    ),
                  );
                },
                tooltip: 'Manage Hostesses',
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _resetToDefaultData(context, provider),
                tooltip: 'Reset to Default Data',
              ),
              const QuickThemeToggle(),
            ],
          ),
          body: Column(
            children: [
              // Search bar for pubs
              Container(
                padding: const EdgeInsets.all(16),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search pubs by name or address...',
                  leading: const Icon(Icons.search),
                  trailing: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                        tooltip: 'Clear search',
                      ),
                  ],
                ),
              ),
              // Results count
              if (_searchQuery.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        '${filteredPubs.length} pub${filteredPubs.length == 1 ? '' : 's'} found',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              // Main content area
              Expanded(
                child: filteredPubs.isEmpty && _searchQuery.isNotEmpty
                    ? _buildNoResults()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredPubs.length,
                        itemBuilder: (context, index) {
                          final pub = filteredPubs[index];
                          return _buildPubCard(context, pub, provider);
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddPubDialog(context, provider),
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
              // Pub image
              if (pub.imagePath != null)
                Container(
                  width: double.infinity,
                  height: 120,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.file(
                      File(pub.imagePath!),
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 120,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.business,
                            size: 40,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                ),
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
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_arrow,
                            color: Colors.orange[700],
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Active Visit',
                            style: TextStyle(
                              color: Colors.orange[700],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No pubs found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search terms',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
