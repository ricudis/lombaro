import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/pub_form_dialog.dart';
import '../widgets/add_hostess_dialog.dart';
import '../widgets/bill_summary_dialog.dart';

import 'active_visit_screen.dart';

/// Screen for displaying pub details and managing visits
class PubDetailScreen extends ConsumerStatefulWidget {
  final Pub pub;

  const PubDetailScreen({
    super.key,
    required this.pub,
  });

  @override
  ConsumerState<PubDetailScreen> createState() => _PubDetailScreenState();
}

class _PubDetailScreenState extends ConsumerState<PubDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _hostessSearchController =
      TextEditingController();
  String _hostessSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _hostessSearchController.addListener(_onHostessSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _hostessSearchController.dispose();
    super.dispose();
  }

  void _onHostessSearchChanged() {
    setState(() {
      _hostessSearchQuery = _hostessSearchController.text.toLowerCase();
    });
  }

  List<Hostess> _getFilteredHostesses(List<Hostess> allHostesses) {
    if (_hostessSearchQuery.isEmpty) {
      return allHostesses;
    }

    return allHostesses.where((hostess) {
      return hostess.name.toLowerCase().contains(_hostessSearchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final provider = ref.watch(appProvider);
        // Get the current pub from the provider to ensure we have the latest data
        final currentPub = provider.pubs.firstWhere(
          (p) => p.id == widget.pub.id,
          orElse: () => widget.pub,
        );
        final hasActiveVisit = provider.hasActiveVisit;
        final isThisPubActive = provider.activeVisit?.pubId == currentPub.id;

        return Scaffold(
          appBar: AppBar(
            title: Text(currentPub.name),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () =>
                    _showEditPubDialog(context, provider, currentPub),
                tooltip: 'Edit Pub',
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
              dividerColor: Colors.white24,
              tabs: const [
                Tab(text: 'Info'),
                Tab(text: 'History'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(context, provider, hasActiveVisit, isThisPubActive),
              _buildHistoryTab(context, provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoTab(BuildContext context, AppProvider provider,
      bool hasActiveVisit, bool isThisPubActive) {
    // Get the current pub from the provider to ensure we have the latest data
    final currentPub = provider.pubs.firstWhere(
      (p) => p.id == widget.pub.id,
    );
    final totalSpent = provider.getTotalSpentAtPub(currentPub.id);
    final visits = provider.getVisitsForPub(currentPub.id);
    final hostesses = provider.getHostessesForPub(currentPub.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pub info card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pub image
                  if (currentPub.imagePath != null)
                    Container(
                      width: double.infinity,
                      height: 200,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(currentPub.imagePath!),
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 200,
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.business,
                                size: 60,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  // Active visit section at the top
                  if (hasActiveVisit && isThisPubActive) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.play_arrow, color: Colors.orange[700]),
                              const SizedBox(width: 8),
                              const Text(
                                'Active Visit',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'You have an active visit at this pub. Continue managing your visit, orders, and hostesses.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ActiveVisitScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Continue Visit'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                textStyle: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Start Visit button (only show if no active visit)
                  if (!hasActiveVisit) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showStartVisitDialog(
                            context, provider, currentPub),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Visit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  Text(
                    currentPub.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentPub.address,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total Spent',
                          Formatters.formatCurrency(totalSpent),
                          Icons.attach_money,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Visits',
                          visits.length.toString(),
                          Icons.receipt,
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Menu Items',
                          currentPub.menuItems.length.toString(),
                          Icons.restaurant_menu,
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Hostesses',
                          hostesses.length.toString(),
                          Icons.people,
                          Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Hostesses section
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
                        'Hostesses',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showAddHostessDialog(
                            context, provider, currentPub),
                        icon: const Icon(Icons.person_add),
                        tooltip: 'Add Hostess',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.indigo[100],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search bar for hostesses
                  if (hostesses.isNotEmpty) ...[
                    SearchBar(
                      controller: _hostessSearchController,
                      hintText: 'Search hostesses by name...',
                      leading: const Icon(Icons.search, size: 20),
                      trailing: [
                        if (_hostessSearchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _hostessSearchController.clear();
                            },
                            tooltip: 'Clear search',
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hostesses.isEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'No hostesses assigned to this pub',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Builder(
                      builder: (context) {
                        final filteredHostesses =
                            _getFilteredHostesses(hostesses);

                        if (filteredHostesses.isEmpty &&
                            _hostessSearchQuery.isNotEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                'No hostesses found',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: filteredHostesses.map((hostess) {
                            return ListTile(
                              leading: hostess.imagePath != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.file(
                                        File(hostess.imagePath!),
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return CircleAvatar(
                                            backgroundColor: Colors.indigo[100],
                                            child: const Icon(Icons.person,
                                                color: Colors.indigo),
                                          );
                                        },
                                      ),
                                    )
                                  : CircleAvatar(
                                      backgroundColor: Colors.indigo[100],
                                      child: const Icon(Icons.person,
                                          color: Colors.indigo),
                                    ),
                              title: Text(hostess.name),
                              subtitle: Text(
                                'Minute: \$${currentPub.minuteRate.toStringAsFixed(3)} • Drink: ${Formatters.formatCurrency(currentPub.drinkPrice)}',
                              ),
                              trailing: IconButton(
                                onPressed: () => _removeHostessFromPub(
                                    hostess.id, currentPub),
                                icon: const Icon(Icons.remove_circle_outline),
                                tooltip: 'Remove from pub',
                                color: Colors.red[300],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Menu section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Menu (${currentPub.menuItems.length} items)',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            _showAddMenuItemDialog(context, currentPub),
                        icon: const Icon(Icons.add),
                        tooltip: 'Add Menu Item',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.green[100],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (currentPub.menuItems.isEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'No menu items added yet',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    ...currentPub.menuItems.map((item) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getCategoryColor(item.category),
                          child: Icon(
                            _getCategoryIcon(item.category),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(item.name),
                        subtitle: Text(
                          '${Formatters.formatCurrency(item.price)} • ${item.category.name}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () =>
                                  _editMenuItem(context, item, currentPub),
                              icon: const Icon(Icons.edit),
                              iconSize: 20,
                              tooltip: 'Edit Menu Item',
                            ),
                            IconButton(
                              onPressed: () =>
                                  _deleteMenuItem(item.id, provider),
                              icon: const Icon(Icons.delete),
                              iconSize: 20,
                              color: Colors.red[300],
                              tooltip: 'Delete Menu Item',
                            ),
                          ],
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
  }

  Widget _buildHistoryTab(BuildContext context, AppProvider provider) {
    // Get the current pub from the provider to ensure we have the latest data
    final currentPub = provider.pubs.firstWhere(
      (p) => p.id == widget.pub.id,
    );
    final visits = provider.getVisitsForPub(currentPub.id);

    return visits.isEmpty
        ? const Center(
            child: Text(
              'No visit history yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: visits.length,
            itemBuilder: (context, index) {
              final visit = visits[index];
              final isRecentlyEnded = visit.endTime != null &&
                  DateTime.now().difference(visit.endTime!).inMinutes < 5;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: isRecentlyEnded ? 4 : 1,
                color: isRecentlyEnded ? Colors.green[50] : null,
                child: ListTile(
                  onTap: () => _showBillSummary(context, visit, provider),
                  leading: CircleAvatar(
                    backgroundColor: visit.isActive
                        ? Colors.green
                        : isRecentlyEnded
                            ? Colors.orange
                            : Colors.grey,
                    child: Icon(
                      visit.isActive
                          ? Icons.play_arrow
                          : isRecentlyEnded
                              ? Icons.check_circle
                              : Icons.stop,
                      color: Colors.white,
                    ),
                  ),
                  title: Row(
                    children: [
                      if (visit.isActive)
                        Text(
                          'Active Visit',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      if (isRecentlyEnded) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Started: ${Formatters.formatDateTime(visit.startTime)}',
                      ),
                      if (visit.endTime != null)
                        Text(
                          'Ended: ${Formatters.formatDateTime(visit.endTime!)}',
                        ),
                      Text(
                        'Duration: ${Formatters.formatDuration(visit.duration)}',
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            Formatters.formatCurrency(
                                visit.calculateTotalBill(currentPub)),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${visit.orders.length} orders',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.receipt,
                        color: Colors.grey[400],
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showStartVisitDialog(
      BuildContext context, AppProvider provider, Pub currentPub) {
    provider.startVisit(currentPub.id).then((_) {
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

  void _showEditPubDialog(
      BuildContext context, AppProvider provider, Pub currentPub) {
    showDialog(
      context: context,
      builder: (context) => PubFormDialog(pub: currentPub),
    ).then((pub) {
      if (pub != null) {
        provider.updatePub(pub).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error updating pub: $error')),
          );
        });
      }
    });
  }

  void _showAddHostessDialog(
      BuildContext context, AppProvider provider, Pub currentPub) {
    showDialog(
      context: context,
      builder: (context) => AddHostessDialog(
        pub: currentPub,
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

  void _removeHostessFromPub(String hostessId, Pub currentPub) {
    final provider = ref.watch(appProvider);
    final hostess = provider.hostesses.firstWhere((h) => h.id == hostessId);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Hostess'),
        content: Text(
            'Are you sure you want to remove ${hostess.name} from this pub?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              provider.removeHostessFromPub(hostessId, currentPub.id).then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${hostess.name} removed from pub')),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error removing hostess: $error')),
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

  void _showAddMenuItemDialog(BuildContext context, Pub currentPub) {
    final formKey = GlobalKey<FormBuilderState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Menu Item'),
        content: SizedBox(
          width: 400,
          child: FormBuilder(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormBuilderTextField(
                  name: 'name',
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 16),
                FormBuilderTextField(
                  name: 'price',
                  decoration: const InputDecoration(
                    labelText: 'Price (\$)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.numeric(),
                    FormBuilderValidators.min(0),
                  ]),
                ),
                const SizedBox(height: 16),
                FormBuilderDropdown<ItemCategory>(
                  name: 'category',
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: ItemCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.name),
                    );
                  }).toList(),
                  validator: FormBuilderValidators.required(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.saveAndValidate() ?? false) {
                final formData = formKey.currentState!.value;
                final newItem = MenuItem.create(
                  name: formData['name'],
                  price: double.parse(formData['price']),
                  category: formData['category'],
                );

                final provider = ref.watch(appProvider);
                final updatedPub = currentPub.copyWith(
                  menuItems: [...currentPub.menuItems, newItem],
                );

                provider.updatePub(updatedPub).then((_) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('${newItem.name} added successfully')),
                  );
                }).catchError((error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error adding menu item: $error')),
                  );
                });
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editMenuItem(BuildContext context, MenuItem item, Pub currentPub) {
    final formKey = GlobalKey<FormBuilderState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Menu Item'),
        content: SizedBox(
          width: 400,
          child: FormBuilder(
            key: formKey,
            initialValue: {
              'name': item.name,
              'price': item.price.toString(),
              'category': item.category,
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormBuilderTextField(
                  name: 'name',
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 16),
                FormBuilderTextField(
                  name: 'price',
                  decoration: const InputDecoration(
                    labelText: 'Price (\$)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.numeric(),
                    FormBuilderValidators.min(0),
                  ]),
                ),
                const SizedBox(height: 16),
                FormBuilderDropdown<ItemCategory>(
                  name: 'category',
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: ItemCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.name),
                    );
                  }).toList(),
                  validator: FormBuilderValidators.required(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.saveAndValidate() ?? false) {
                final formData = formKey.currentState!.value;
                final updatedItem = item.copyWith(
                  name: formData['name'],
                  price: double.parse(formData['price']),
                  category: formData['category'],
                );

                final provider = ref.watch(appProvider);
                final updatedMenuItems = currentPub.menuItems.map((menuItem) {
                  return menuItem.id == item.id ? updatedItem : menuItem;
                }).toList();

                final updatedPub = currentPub.copyWith(
                  menuItems: updatedMenuItems,
                );

                provider.updatePub(updatedPub).then((_) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('${updatedItem.name} updated successfully')),
                  );
                }).catchError((error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating menu item: $error')),
                  );
                });
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _deleteMenuItem(String itemId, AppProvider provider) {
    provider.deleteMenuItem(widget.pub.id, itemId).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting menu item: $error')),
      );
    });
  }

  Color _getCategoryColor(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Colors.blue[100]!;
      case ItemCategory.food:
        return Colors.orange[100]!;
      case ItemCategory.service:
        return Colors.indigo[100]!;
      case ItemCategory.hostessTime:
        return Colors.purple[100]!;
      case ItemCategory.hostessDrink:
        return Colors.pink[100]!;
      case ItemCategory.hostessTip:
        return Colors.green[100]!;
    }
  }

  IconData _getCategoryIcon(ItemCategory category) {
    switch (category) {
      case ItemCategory.drink:
        return Icons.local_bar;
      case ItemCategory.food:
        return Icons.restaurant;
      case ItemCategory.service:
        return Icons.person;
      case ItemCategory.hostessTime:
        return Icons.access_time;
      case ItemCategory.hostessDrink:
        return Icons.local_bar;
      case ItemCategory.hostessTip:
        return Icons.tips_and_updates;
    }
  }

  void _showBillSummary(
      BuildContext context, Visit visit, AppProvider provider) {
    final hostesses = provider.getHostessesForPub(widget.pub.id);

    showDialog(
      context: context,
      builder: (context) => BillSummaryDialog(
        visit: visit,
        pub: widget.pub,
        hostesses: hostesses,
      ),
    );
  }
}
