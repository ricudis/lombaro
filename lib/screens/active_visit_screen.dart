import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/order_item_widget.dart';
import '../widgets/add_order_dialog.dart';
import '../widgets/change_hostess_dialog.dart';
import '../widgets/add_tip_dialog.dart';
import '../widgets/bill_summary_dialog.dart';

/// Screen for managing an active visit
class ActiveVisitScreen extends StatelessWidget {
  const ActiveVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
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
        
        // Get selected hostesses for this visit
        final selectedHostesses = hostesses
            .where((h) => activeVisit.allHostessIds.contains(h.id))
            .toList();

        // Get current hostess (from most recent service order or first selected)
        final currentHostessId = activeVisit.currentHostessId;
        final currentHostess = currentHostessId != null
            ? hostesses.firstWhere(
                (h) => h.id == currentHostessId,
                orElse: () => selectedHostesses.isNotEmpty
                    ? selectedHostesses.first
                    : Hostess.create(name: 'Unknown'),
              )
            : selectedHostesses.isNotEmpty
                ? selectedHostesses.first
                : Hostess.create(name: 'Unknown');

        return Scaffold(
          appBar: AppBar(
            title: Text('Visit at ${pub.name}'),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                onPressed: () => _showBillSummary(context, activeVisit, hostesses),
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
                                Text(
                                  selectedHostesses.length == 1
                                      ? 'Hostess'
                                      : 'Hostesses (${selectedHostesses.length})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  selectedHostesses.length == 1
                                      ? selectedHostesses.first.name
                                      : selectedHostesses.map((h) => h.name).join(', '),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (selectedHostesses.length > 1) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Current: ${currentHostess.name}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Duration',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                Formatters.formatDuration(activeVisit.duration),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showAddOrderDialog(
                                context, pub, hostesses, currentHostess.id),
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
                              onPressed: () => _showChangeHostessDialog(
                                context, hostesses, currentHostess.id, pub, activeVisit),
                              icon: const Icon(Icons.swap_horiz),
                              label: const Text('Change Hostess'),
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
                        itemCount: activeVisit.orders.length,
                        itemBuilder: (context, index) {
                          final order = activeVisit.orders[index];
                          final orderHostess = hostesses.firstWhere(
                            (h) => h.id == order.hostessId,
                            orElse: () => Hostess.create(name: 'Unknown'),
                          );
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            child: ExpansionTile(
                              title: Text(
                                'Order ${index + 1} - ${orderHostess.name}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${Formatters.formatDateTime(order.timestamp)} • ${Formatters.formatCurrency(order.totalCost)}',
                              ),
                              children: order.items.map((item) {
                                return OrderItemWidget(orderItem: item);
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
                      color: Colors.grey.withOpacity(0.3),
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
                            'Total',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            Formatters.formatCurrency(activeVisit.totalOrderCost),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddTipDialog(context, activeVisit),
                      icon: const Icon(Icons.tips_and_updates),
                      label: const Text('Add Tip'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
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

  void _showAddOrderDialog(
    BuildContext context,
    Pub pub,
    List<Hostess> hostesses,
    String currentHostessId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddOrderDialog(
        menuItems: pub.menuItems,
        hostesses: hostesses,
        currentHostessId: currentHostessId,
      ),
    ).then((order) {
      if (order != null) {
        final provider = context.read<AppProvider>();
        provider.addOrder(order).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding order: $error')),
          );
        });
      }
    });
  }

  void _showChangeHostessDialog(
    BuildContext context,
    List<Hostess> hostesses,
    String currentHostessId,
    Pub pub,
    Visit activeVisit,
  ) {
    // Filter to only show hostesses selected for this visit
    final selectedHostesses = hostesses
        .where((h) => activeVisit.allHostessIds.contains(h.id))
        .toList();

    showDialog(
      context: context,
      builder: (context) => ChangeHostessDialog(
        availableHostesses: selectedHostesses,
        currentHostessId: currentHostessId,
        pub: pub,
      ),
    ).then((selectedHostessId) {
      if (selectedHostessId != null) {
        final provider = context.read<AppProvider>();
        provider.changeHostess(selectedHostessId).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error changing hostess: $error')),
          );
        });
      }
    });
  }

  void _showAddTipDialog(BuildContext context, Visit activeVisit) {
    showDialog(
      context: context,
      builder: (context) => AddTipDialog(
        currentTip: activeVisit.tip,
        totalOrderCost: activeVisit.totalOrderCost,
      ),
    ).then((tipAmount) {
      if (tipAmount != null) {
        final provider = context.read<AppProvider>();
        provider.addTip(tipAmount).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding tip: $error')),
          );
        });
      }
    });
  }

  void _showBillSummary(
    BuildContext context,
    Visit activeVisit,
    List<Hostess> hostesses,
  ) {
    final provider = context.read<AppProvider>();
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
              provider.endVisit().then((_) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Visit ended successfully! Check the History tab to view details.'),
                    duration: Duration(seconds: 3),
                  ),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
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

Widget _buildHostessTimingInfo(Visit visit, List<Hostess> hostesses) {
  final activeAssignments = visit.activeHostessAssignments;

  if (activeAssignments.isEmpty) {
    return const SizedBox.shrink();
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: activeAssignments.map((assignment) {
      final hostess = hostesses.firstWhere(
        (h) => h.id == assignment.hostessId,
        orElse: () => Hostess.create(name: 'Unknown'),
      );

      final duration = assignment.duration;
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;

      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(
          '${hostess.name}: ${hours}h ${minutes}m',
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      );
    }).toList(),
  );
}
