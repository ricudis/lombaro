import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/pub_form_dialog.dart';
import '../widgets/global_search_bar.dart';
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
  @override
  void initState() {
    super.initState();

    // Initialize the provider when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // final provider = context.read<AppProvider>();
      final provider = ref.read(appProvider);
      await provider.initialize();

      // Check if there's an active visit and navigate to it (only once)
      if (provider.hasActiveVisit && !provider.hasInitialNavigationToActiveVisit) {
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final provider = ref.watch(appProvider);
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
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(60),
              child: GlobalSearchBar(
                showSuggestions: true,
                showHistory: true,
              ),
            ),
          ),
          body: Consumer(
            builder: (context, ref, child) {
              final searchState = ref.watch(searchProvider);
              
              // Show search results if available
              if (searchState.hasSearchResults) {
                return _buildSearchResults(searchState);
              }
              
              // Show default pub list
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.pubs.length,
                itemBuilder: (context, index) {
                  final pub = provider.pubs[index];
                  return _buildPubCard(context, pub, provider);
                },
              );
            },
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

  Widget _buildSearchResults(dynamic searchProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: searchProvider.searchResults.length,
      itemBuilder: (context, index) {
        final result = searchProvider.searchResults[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: _getSearchResultIcon(result.type),
            title: Text(result.title),
            subtitle: Text(result.subtitle),
            trailing: Text(
              '${(result.relevance * 100).round()}%',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            onTap: () {
              // Handle search result selection
              _handleSearchResultTap(result);
            },
          ),
        );
      },
    );
  }

  Widget _getSearchResultIcon(SearchType type) {
    switch (type) {
      case SearchType.pub:
        return const CircleAvatar(
          backgroundColor: Colors.indigo,
          child: Icon(Icons.local_bar, color: Colors.white),
        );
      case SearchType.hostess:
        return const CircleAvatar(
          backgroundColor: Colors.pink,
          child: Icon(Icons.person, color: Colors.white),
        );
      case SearchType.visit:
        return const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.receipt, color: Colors.white),
        );
      case SearchType.order:
        return const CircleAvatar(
          backgroundColor: Colors.orange,
          child: Icon(Icons.shopping_cart, color: Colors.white),
        );
      case SearchType.all:
        return const CircleAvatar(
          backgroundColor: Colors.grey,
          child: Icon(Icons.search, color: Colors.white),
        );
    }
  }

  void _handleSearchResultTap(SearchResult result) {
    // TODO: Implement navigation based on search result type
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${result.title}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
