import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../widgets/add_hostess_dialog.dart';
import 'hostess_detail_screen.dart';

/// Screen for displaying all hostesses
class HostessOverviewScreen extends ConsumerStatefulWidget {
  const HostessOverviewScreen({super.key});

  @override
  ConsumerState<HostessOverviewScreen> createState() =>
      _HostessOverviewScreenState();
}

class _HostessOverviewScreenState extends ConsumerState<HostessOverviewScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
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

  List<Hostess> _getFilteredHostesses(List<Hostess> allHostesses) {
    if (_searchQuery.isEmpty) {
      return allHostesses;
    }

    return allHostesses.where((hostess) {
      return hostess.name.toLowerCase().contains(_searchQuery) ||
          hostess.contact.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
          final filteredHostesses = _getFilteredHostesses(hostesses);

          return Column(
            children: [
              // Search bar for hostesses
              Container(
                padding: const EdgeInsets.all(16),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search hostesses by name or contact...',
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
                        '${filteredHostesses.length} hostess${filteredHostesses.length == 1 ? '' : 'es'} found',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              // Main content
              Expanded(
                child: hostesses.isEmpty
                    ? const Center(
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
                      )
                    : filteredHostesses.isEmpty && _searchQuery.isNotEmpty
                        ? _buildNoResults()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredHostesses.length,
                            itemBuilder: (context, index) {
                              final hostess = filteredHostesses[index];
                              final pubs = provider.pubs
                                  .where(
                                      (pub) => hostess.pubIds.contains(pub.id))
                                  .toList();

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  onTap: () => _navigateToHostessDetail(
                                      context, hostess),
                                  leading: hostess.imagePath != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Image.file(
                                            File(hostess.imagePath!),
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return CircleAvatar(
                                                backgroundColor:
                                                    Colors.indigo[100],
                                                child: Text(
                                                  hostess.name.isNotEmpty
                                                      ? hostess.name[0]
                                                          .toUpperCase()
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
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hostesses found',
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

  void _navigateToHostessDetail(BuildContext context, Hostess hostess) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HostessDetailScreen(hostess: hostess),
      ),
    );
  }

  void _showAddHostessDialog(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(appProvider);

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
