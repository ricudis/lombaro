import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/order_item_widget.dart';
import '../widgets/add_order_dialog.dart';
import '../widgets/add_hostess_to_visit_dialog.dart';
import '../widgets/add_hostess_item_dialog.dart';
import '../widgets/add_personal_tip_dialog.dart';
import '../widgets/bill_summary_dialog.dart';
import 'home_screen.dart';

/// Screen for managing an active visit
class ActiveVisitScreen extends ConsumerWidget {
  const ActiveVisitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Consumer(
      builder: (context, ref, child) {
        final provider = ref.watch(appProvider);
        final activeVisit = provider.activeVisit;
        if (activeVisit == null || !activeVisit.isActive) {
          return const Scaffold(
            body: Center(
              child: Text('No active visit'),
            ),
          );
        }

        final pub = provider.pubs.firstWhere(
          (p) => p.id == activeVisit.pubId,
          orElse: () => Pub.create(
            name: 'Unknown Pub',
            address: 'Unknown Address',
          ),
        );
        final hostesses = provider.getHostessesForPub(pub.id);

        // Get active hostesses for this visit
        final activeHostesses = hostesses
            .where((h) => activeVisit.activeHostessIds.contains(h.id))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
                'Visit at ${pub.name} • ${Formatters.formatDuration(activeVisit.duration)}'),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const HomeScreen(),
                ),
              ),
              tooltip: 'Back to Pubs',
            ),
            actions: [
              IconButton(
                onPressed: () =>
                    _showBillSummary(context, activeVisit, hostesses, ref),
                icon: const Icon(Icons.receipt),
                tooltip: 'View Bill',
              ),
            ],
          ),
          body: Column(
            children: [
              // Visit info card
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (activeHostesses.isNotEmpty) ...[
                                  Text(
                                    activeHostesses.length == 1
                                        ? 'Hostess'
                                        : 'Hostesses (${activeHostesses.length})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: activeHostesses.map((hostess) {
                                      final isActive = activeVisit
                                          .activeHostessIds
                                          .contains(hostess.id);
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 8),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                // Hostess image
                                                hostess.imagePath != null
                                                    ? ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(15),
                                                        child: Image.file(
                                                          File(hostess
                                                              .imagePath!),
                                                          width: 30,
                                                          height: 30,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (context, error,
                                                                  stackTrace) {
                                                            return CircleAvatar(
                                                              radius: 15,
                                                              backgroundColor:
                                                                  Colors.indigo[
                                                                      100],
                                                              child: Text(
                                                                hostess.name
                                                                        .isNotEmpty
                                                                    ? hostess
                                                                        .name[0]
                                                                        .toUpperCase()
                                                                    : '?',
                                                                style:
                                                                    const TextStyle(
                                                                  color: Colors
                                                                      .indigo,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 12,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      )
                                                    : CircleAvatar(
                                                        radius: 15,
                                                        backgroundColor:
                                                            Colors.indigo[100],
                                                        child: Text(
                                                          hostess.name
                                                                  .isNotEmpty
                                                              ? hostess.name[0]
                                                                  .toUpperCase()
                                                              : '?',
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                Colors.indigo,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        hostess.name,
                                                        style: const TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        Formatters.formatDuration(
                                                            activeVisit
                                                                .getHostessDuration(
                                                                    hostess
                                                                        .id)),
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        Formatters.formatCurrency(
                                                            pub.calculateServiceCost(
                                                                activeVisit
                                                                    .getHostessDuration(
                                                                        hostess
                                                                            .id))),
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors
                                                              .indigo[700],
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if (isActive) ...[
                                                  IconButton(
                                                    onPressed: () =>
                                                        _showAddHostessDrinkDialog(
                                                            context,
                                                            hostess,
                                                            pub,
                                                            provider),
                                                    icon: const Icon(
                                                        Icons.local_bar,
                                                        color: Colors.pink,
                                                        size: 20),
                                                    tooltip:
                                                        'Add hostess drink',
                                                    padding: EdgeInsets.zero,
                                                    constraints:
                                                        const BoxConstraints(),
                                                  ),
                                                  IconButton(
                                                    onPressed: () =>
                                                        _showAddHostessTipDialog(
                                                            context,
                                                            hostess,
                                                            pub,
                                                            provider),
                                                    icon: const Icon(
                                                        Icons.tips_and_updates,
                                                        color: Colors.green,
                                                        size: 20),
                                                    tooltip: 'Add hostess tip',
                                                    padding: EdgeInsets.zero,
                                                    constraints:
                                                        const BoxConstraints(),
                                                  ),
                                                  IconButton(
                                                    onPressed: () =>
                                                        _showAddPersonalTipDialog(
                                                            context,
                                                            hostess,
                                                            provider),
                                                    icon: const Icon(
                                                        Icons.card_giftcard,
                                                        color: Colors.indigo,
                                                        size: 20),
                                                    tooltip:
                                                        'Give personal tip',
                                                    padding: EdgeInsets.zero,
                                                    constraints:
                                                        const BoxConstraints(),
                                                  ),
                                                  IconButton(
                                                    onPressed: () =>
                                                        _removeHostessFromVisit(
                                                            context,
                                                            hostess.id,
                                                            provider),
                                                    icon: const Icon(
                                                        Icons.remove_circle,
                                                        color: Colors.red,
                                                        size: 20),
                                                    tooltip: 'Remove hostess',
                                                    padding: EdgeInsets.zero,
                                                    constraints:
                                                        const BoxConstraints(),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showAddOrderDialog(context, pub, ref),
                              icon: const Icon(Icons.add),
                              label: const Text('Add Order'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showAddHostessDialog(context,
                                  hostesses, activeVisit, pub, provider),
                              icon: const Icon(Icons.person_add),
                              label: const Text('Add Hostess'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Orders list
              Expanded(
                child: activeVisit.orders.isEmpty
                    ? const Center(
                        child: Text(
                          'No orders yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: activeVisit.orders
                            .where((order) => !order.items.any((item) =>
                                item.category == ItemCategory.hostessTime))
                            .length,
                        itemBuilder: (context, index) {
                          final nonHostessTimeOrders = activeVisit.orders
                              .where((order) => !order.items.any((item) =>
                                  item.category == ItemCategory.hostessTime))
                              .toList();
                          final order = nonHostessTimeOrders[index];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            child: ExpansionTile(
                              title: Text(
                                _getOrderTypeTitle(order),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${Formatters.formatDateTime(order.timestamp)} • ${Formatters.formatCurrency(order.totalCost)}',
                              ),
                              children: order.items.map((item) {
                                // Get hostess name for hostess-specific items
                                String? hostessName;
                                if (item.category ==
                                        ItemCategory.hostessDrink ||
                                    item.category == ItemCategory.hostessTip ||
                                    item.category == ItemCategory.hostessTime) {
                                  final hostess = hostesses.firstWhere(
                                    (h) => h.id == order.hostessId,
                                    orElse: () =>
                                        Hostess.create(name: 'Unknown'),
                                  );
                                  hostessName = hostess.name;
                                }

                                return OrderItemWidget(
                                  orderItem: item,
                                  hostessName: hostessName,
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
              ),

              // Bottom action bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.3),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, -1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Bill',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            Formatters.formatCurrency(
                                activeVisit.calculateTotalBill(pub)),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _endVisit(context, provider),
                      icon: const Icon(Icons.stop),
                      label: const Text('End Visit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Get a descriptive title for the order based on its items
  String _getOrderTypeTitle(Order order) {
    if (order.items.isEmpty) {
      return 'Empty Order';
    }

    // Get unique categories in the order
    final categories = order.items.map((item) => item.category).toSet();

    // If all items are the same category, show that category
    if (categories.length == 1) {
      final category = categories.first;
      switch (category) {
        case ItemCategory.drink:
          return 'Drink Order';
        case ItemCategory.food:
          return 'Food Order';
        case ItemCategory.service:
          return 'Service Order';
        case ItemCategory.hostessTime:
          return 'Hostess Time';
        case ItemCategory.hostessDrink:
          return 'Hostess Drink';
        case ItemCategory.hostessTip:
          return 'Hostess Tip';
      }
    }

    // If mixed categories, determine the primary type
    if (categories.contains(ItemCategory.hostessTime)) {
      return 'Hostess Service';
    } else if (categories.contains(ItemCategory.hostessDrink)) {
      return 'Hostess Drink';
    } else if (categories.contains(ItemCategory.hostessTip)) {
      return 'Hostess Tip';
    } else if (categories.contains(ItemCategory.food) &&
        categories.contains(ItemCategory.drink)) {
      return 'Food & Drink Order';
    } else if (categories.contains(ItemCategory.food)) {
      return 'Food Order';
    } else if (categories.contains(ItemCategory.drink)) {
      return 'Drink Order';
    } else if (categories.contains(ItemCategory.service)) {
      return 'Service Order';
    }

    // Fallback for any other combinations
    return 'Mixed Order';
  }

  void _showAddOrderDialog(
    BuildContext context,
    Pub pub,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddOrderDialog(
        menuItems: pub.menuItems,
      ),
    ).then((order) {
      if (order != null) {
        final provider = ref.watch(appProvider);
        provider.addOrder(order).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding order: $error')),
          );
        });
      }
    });
  }

  void _showAddHostessDialog(
    BuildContext context,
    List<Hostess> hostesses,
    Visit activeVisit,
    Pub pub,
    AppProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddHostessToVisitDialog(
        availableHostesses: hostesses,
        assignedHostessIds: activeVisit.activeHostessIds,
        pub: pub,
      ),
    ).then((selectedHostessId) {
      if (selectedHostessId != null) {
        provider.addHostessToVisit(selectedHostessId).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Hostess added to visit successfully')),
          );
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding hostess: $error')),
          );
        });
      }
    });
  }

  void _removeHostessFromVisit(
    BuildContext context,
    String hostessId,
    AppProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Hostess'),
        content: const Text(
          'Are you sure you want to remove this hostess from the visit? '
          'Their time will be tracked until removal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              provider.removeHostessFromVisit(hostessId).then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Hostess removed from visit successfully')),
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

  void _showAddHostessDrinkDialog(
    BuildContext context,
    Hostess hostess,
    Pub pub,
    AppProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddHostessItemDialog(
        hostess: hostess,
        itemType: ItemCategory.hostessDrink,
        pub: pub,
      ),
    ).then((order) {
      if (order != null) {
        provider.addOrder(order).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Hostess drink added successfully')),
          );
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding hostess drink: $error')),
          );
        });
      }
    });
  }

  void _showAddHostessTipDialog(
    BuildContext context,
    Hostess hostess,
    Pub pub,
    AppProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddHostessItemDialog(
        hostess: hostess,
        itemType: ItemCategory.hostessTip,
        pub: pub,
      ),
    ).then((order) {
      if (order != null) {
        provider.addOrder(order).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Hostess tip added successfully')),
          );
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding hostess tip: $error')),
          );
        });
      }
    });
  }

  void _showAddPersonalTipDialog(
    BuildContext context,
    Hostess hostess,
    AppProvider provider,
  ) {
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

  void _showBillSummary(
    BuildContext context,
    Visit activeVisit,
    List<Hostess> hostesses,
    WidgetRef ref,
  ) {
    final provider = ref.watch(appProvider);
    final pub = provider.pubs.firstWhere(
      (p) => p.id == activeVisit.pubId,
      orElse: () => Pub.create(name: 'Unknown', address: 'Unknown'),
    );

    showDialog(
      context: context,
      builder: (context) => BillSummaryDialog(
        visit: activeVisit,
        pub: pub,
        hostesses: hostesses,
      ),
    );
  }

  void _endVisit(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Visit'),
        content: const Text(
          'Are you sure you want to end this visit? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();

              // Store context before async operations
              final navigatorContext = Navigator.of(context);
              final scaffoldContext = ScaffoldMessenger.of(context);

              // Get current visit data before ending it
              final currentVisit = provider.activeVisit;
              final currentPub = provider.pubs.firstWhere(
                (p) => p.id == currentVisit!.pubId,
                orElse: () => Pub.create(name: 'Unknown', address: 'Unknown'),
              );
              final currentHostesses =
                  provider.getHostessesForPub(currentPub.id);

              provider.endVisit().then((_) {
                // Show bill summary dialog for the completed visit
                final completedVisit =
                    provider.visits.last; // The visit that was just ended

                showDialog(
                  context: context,
                  barrierDismissible: false, // User must click close
                  builder: (dialogContext) => BillSummaryDialog(
                    visit: completedVisit,
                    pub: currentPub,
                    hostesses: currentHostesses,
                  ),
                ).then((_) {
                  // After user closes the bill summary, navigate to home screen
                  navigatorContext.pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const HomeScreen(),
                    ),
                    (route) => false, // Remove all previous routes
                  );
                  // Show success message
                  scaffoldContext.showSnackBar(
                    const SnackBar(
                      content: Text('Visit ended successfully!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                });
              }).catchError((error) {
                scaffoldContext.showSnackBar(
                  SnackBar(content: Text('Error ending visit: $error')),
                );
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('End Visit'),
          ),
        ],
      ),
    );
  }
}
