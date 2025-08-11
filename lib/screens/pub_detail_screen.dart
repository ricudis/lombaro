import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/change_waitress_dialog.dart';
import '../widgets/pub_form_dialog.dart';
import '../widgets/add_waitress_dialog.dart';
import 'active_visit_screen.dart';

/// Screen for displaying pub details and managing visits
class PubDetailScreen extends StatefulWidget {
  final Pub pub;

  const PubDetailScreen({
    super.key,
    required this.pub,
  });

  @override
  State<PubDetailScreen> createState() => _PubDetailScreenState();
}

class _PubDetailScreenState extends State<PubDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // Get the current pub data from the provider
        final currentPub = provider.pubs.firstWhere(
          (p) => p.id == widget.pub.id,
          orElse: () => widget.pub,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(currentPub.name),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditPubDialog(context),
                tooltip: 'Edit Pub',
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Info'),
                Tab(text: 'Menu'),
                Tab(text: 'History'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(),
              _buildMenuTab(),
              _buildHistoryTab(),
            ],
          ),
          floatingActionButton: Consumer<AppProvider>(
            builder: (context, provider, child) {
              if (provider.hasActiveVisit) {
                if (provider.activeVisit?.pubId == currentPub.id) {
                  return FloatingActionButton.extended(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ActiveVisitScreen(),
                        ),
                      );
                    },
                    backgroundColor: Colors.green,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Continue Visit'),
                  );
                } else {
                  return FloatingActionButton.extended(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please end your current visit first'),
                        ),
                      );
                    },
                    backgroundColor: Colors.grey,
                    icon: const Icon(Icons.block),
                    label: const Text('Visit in Progress'),
                  );
                }
              } else {
                return FloatingActionButton.extended(
                  onPressed: () => _showStartVisitDialog(context),
                  backgroundColor: Theme.of(context).primaryColor,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Visit'),
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildInfoTab() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final waitresses = provider.getWaitressesForPub(widget.pub.id);
        final totalSpent = provider.getTotalSpentAtPub(widget.pub.id);
        final visits = provider.getVisitsForPub(widget.pub.id);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pub Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow('Name', widget.pub.name),
                      _buildInfoRow('Address', widget.pub.address),
                      _buildInfoRow(
                          'Total Spent', Formatters.formatCurrency(totalSpent)),
                      _buildInfoRow('Total Visits', visits.length.toString()),
                      _buildInfoRow(
                          'Menu Items', widget.pub.menuItems.length.toString()),
                      _buildInfoRow('Waitresses', waitresses.length.toString()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Waitresses',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _showAddWaitressDialog(context),
                            icon: const Icon(Icons.person_add),
                            tooltip: 'Add Waitress',
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.purple[100],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (waitresses.isEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                              'No waitresses assigned to this pub',
                              style: TextStyle(
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        ...waitresses.map((waitress) {
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.purple[100],
                              child: const Icon(Icons.person,
                                  color: Colors.purple),
                            ),
                            title: Text(waitress.name),
                            subtitle: Text(
                              'Hourly: ${Formatters.formatCurrency(widget.pub.hourlyRate)} • Drink: ${Formatters.formatCurrency(widget.pub.drinkPrice)}',
                            ),
                            trailing: IconButton(
                              onPressed: () =>
                                  _removeWaitressFromPub(waitress.id),
                              icon: const Icon(Icons.remove_circle_outline),
                              tooltip: 'Remove from pub',
                              color: Colors.red[300],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuTab() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return DefaultTabController(
          length: ItemCategory.values.length,
          child: Column(
            children: [
              TabBar(
                tabs: ItemCategory.values.map((category) {
                  return Tab(
                    text: Formatters.getCategoryName(category.name),
                  );
                }).toList(),
              ),
              Expanded(
                child: TabBarView(
                  children: ItemCategory.values.map((category) {
                    final items = provider.getMenuItemsByCategory(
                        widget.pub.id, category);
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getCategoryColor(item.category),
                              child: Text(
                                Formatters.getCategoryIcon(item.category.name),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(child: Text(item.name)),
                                if (item.isFavorite)
                                  const Icon(
                                    Icons.favorite,
                                    color: Colors.red,
                                    size: 16,
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              Formatters.formatCurrency(item.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                item.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color:
                                    item.isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: () {
                                provider.toggleFavorite(widget.pub.id, item.id);
                              },
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final visits = provider.getVisitsForPub(widget.pub.id);

        if (visits.isEmpty) {
          return const Center(
            child: Text('No visit history'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: visits.length,
          itemBuilder: (context, index) {
            final visit = visits[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: visit.isActive ? Colors.green : Colors.grey,
                  child: Icon(
                    visit.isActive ? Icons.play_arrow : Icons.check,
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  visit.isActive ? 'Active Visit' : 'Completed Visit',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Formatters.formatDate(visit.startTime)} • ${Formatters.formatDuration(visit.duration)}',
                    ),
                    Text(
                      'Total: ${Formatters.formatCurrency(visit.totalBill)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                trailing: Text(
                  '${visit.orders.length} orders',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _showStartVisitDialog(BuildContext context) {
    final provider = context.read<AppProvider>();
    final waitresses = provider.getWaitressesForPub(widget.pub.id);

    if (waitresses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No waitresses available at this pub'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => ChangeWaitressDialog(
        availableWaitresses: waitresses,
        currentWaitressId: waitresses.first.id,
        pub: widget.pub,
      ),
    ).then((selectedWaitressId) {
      if (selectedWaitressId != null) {
        provider.startVisit(widget.pub.id, selectedWaitressId).then((_) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ActiveVisitScreen(),
            ),
          );
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        });
      }
    });
  }

  Color _getCategoryColor(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Colors.blue[100]!;
      case ItemCategory.food:
        return Colors.orange[100]!;
      case ItemCategory.service:
        return Colors.purple[100]!;
    }
  }

  void _showEditPubDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => PubFormDialog(pub: widget.pub),
    ).then((result) {
      if (result != null) {
        final action = result['action'] as String;
        final pub = result['pub'] as Pub;
        final provider = context.read<AppProvider>();

        switch (action) {
          case 'edit':
            provider.updatePub(pub).then((_) {
              // Force the screen to rebuild with updated data
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${pub.name} updated successfully')),
              );
            }).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error updating pub: $error')),
              );
            });
            break;
          case 'delete':
            provider.deletePub(pub.id).then((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${pub.name} deleted successfully')),
              );
              Navigator.of(context).pop(); // Go back to home screen
            }).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error deleting pub: $error')),
              );
            });
            break;
        }
      }
    });
  }

  void _showAddWaitressDialog(BuildContext context) {
    final provider = context.read<AppProvider>();

    showDialog(
      context: context,
      builder: (context) => AddWaitressDialog(
        pub: widget.pub,
        allWaitresses: provider.waitresses,
      ),
    ).then((result) {
      if (result != null) {
        final action = result['action'] as String;
        final waitress = result['waitress'] as Waitress;

        switch (action) {
          case 'create':
            provider.addWaitress(waitress).then((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${waitress.name} added successfully')),
              );
            }).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error adding waitress: $error')),
              );
            });
            break;
          case 'link':
            provider.updateWaitress(waitress).then((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${waitress.name} linked successfully')),
              );
            }).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error linking waitress: $error')),
              );
            });
            break;
        }
      }
    });
  }

  void _removeWaitressFromPub(String waitressId) {
    final provider = context.read<AppProvider>();
    final waitress = provider.waitresses.firstWhere((w) => w.id == waitressId);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Waitress'),
        content: Text(
            'Are you sure you want to remove ${waitress.name} from this pub?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              provider
                  .removeWaitressFromPub(waitressId, widget.pub.id)
                  .then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${waitress.name} removed from pub')),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error removing waitress: $error')),
                );
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
