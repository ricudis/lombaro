import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../widgets/order_item_widget.dart';
import '../widgets/add_order_dialog.dart';
import '../widgets/change_waitress_dialog.dart';
import '../widgets/add_tip_dialog.dart';
import '../widgets/bill_summary_dialog.dart';

/// Screen for managing an active pub visit
class ActiveVisitScreen extends StatelessWidget {
  const ActiveVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final activeVisit = provider.activeVisit;

        // Show loading if data is not ready
        if (provider.pubs.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Active Visit'),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (activeVisit == null || !activeVisit.isActive) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Active Visit'),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            body: const Center(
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
        final waitresses = provider.getWaitressesForPub(pub.id);
        // Get selected waitresses for this visit
        final selectedWaitresses = waitresses
            .where((w) => activeVisit.allWaitressIds.contains(w.id))
            .toList();
        
        // Get current waitress (from most recent order or first selected)
        final currentWaitressId = activeVisit.currentWaitressId;
        final currentWaitress = currentWaitressId != null
            ? waitresses.firstWhere(
                (w) => w.id == currentWaitressId,
                orElse: () => selectedWaitresses.isNotEmpty 
                    ? selectedWaitresses.first 
                    : Waitress.create(name: 'Unknown'),
              )
            : selectedWaitresses.isNotEmpty 
                ? selectedWaitresses.first 
                : Waitress.create(name: 'Unknown');

        return Scaffold(
          appBar: AppBar(
            title: Text(pub.name),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.receipt),
                onPressed: () =>
                    _showBillSummary(context, activeVisit, pub, waitresses),
                tooltip: 'Bill Summary',
              ),
              IconButton(
                icon: const Icon(Icons.stop),
                onPressed: () => _showEndVisitDialog(context, provider),
                tooltip: 'End Visit',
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Active Visit',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Started: ${Formatters.formatDateTime(activeVisit.startTime)}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.formatVisitDuration(
                                    activeVisit.duration),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                'Duration',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedWaitresses.length == 1 
                                      ? 'Waitress' 
                                      : 'Waitresses (${selectedWaitresses.length})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  selectedWaitresses.length == 1
                                      ? selectedWaitresses.first.name
                                      : selectedWaitresses.map((w) => w.name).join(', '),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (selectedWaitresses.length > 1) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Current: ${currentWaitress.name}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                _buildWaitressTimingInfo(activeVisit, selectedWaitresses),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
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
                                    activeVisit.totalBill),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddOrderDialog(context, provider,
                            pub, waitresses, currentWaitress.id),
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
                        onPressed: () => _showChangeWaitressDialog(
                            context, waitresses, currentWaitress.id, pub, activeVisit),
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text('Change Waitress'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddTipDialog(
                            context, provider, activeVisit.tip),
                        icon: const Icon(Icons.tips_and_updates),
                        label: const Text('Add Tip'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Orders list
              Expanded(
                child: activeVisit.orders.isEmpty
                    ? const Center(
                        child: Text('No orders yet'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: activeVisit.orders.length,
                        itemBuilder: (context, index) {
                          final order = activeVisit.orders[index];
                          final orderWaitress = waitresses.firstWhere(
                            (w) => w.id == order.waitressId,
                            orElse: () => waitresses.first,
                          );

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ExpansionTile(
                              title: Text(
                                'Order ${index + 1} - ${orderWaitress.name}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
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
            ],
          ),
        );
      },
    );
  }

  void _showAddOrderDialog(
    BuildContext context,
    AppProvider provider,
    Pub pub,
    List<Waitress> waitresses,
    String currentWaitressId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddOrderDialog(
        menuItems: pub.menuItems,
        waitresses: waitresses,
        currentWaitressId: currentWaitressId,
      ),
    ).then((result) {
      if (result != null) {
        final items = result['items'] as List<OrderItem>;
        final waitressId = result['waitressId'] as String;

        provider.addOrder(items, waitressId).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        });
      }
    });
  }

  void _showChangeWaitressDialog(
    BuildContext context,
    List<Waitress> waitresses,
    String currentWaitressId,
    Pub pub,
    Visit activeVisit,
  ) {
    // Filter to only show waitresses selected for this visit
    final selectedWaitresses = waitresses
        .where((w) => activeVisit.allWaitressIds.contains(w.id))
        .toList();
        
    showDialog(
      context: context,
      builder: (context) => ChangeWaitressDialog(
        availableWaitresses: selectedWaitresses,
        currentWaitressId: currentWaitressId,
        pub: pub,
      ),
    ).then((selectedWaitressId) {
      if (selectedWaitressId != null) {
        final provider = context.read<AppProvider>();
        provider.changeWaitress(selectedWaitressId).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        });
      }
    });
  }

  void _showAddTipDialog(
    BuildContext context,
    AppProvider provider,
    double currentTip,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddTipDialog(currentTip: currentTip),
    ).then((tipAmount) {
      if (tipAmount != null) {
        provider.addTip(tipAmount).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        });
      }
    });
  }

  void _showBillSummary(
    BuildContext context,
    Visit visit,
    Pub pub,
    List<Waitress> waitresses,
  ) {
    showDialog(
      context: context,
      builder: (context) => BillSummaryDialog(
        visit: visit,
        pub: pub,
        waitresses: waitresses,
      ),
    );
  }

  void _showEndVisitDialog(BuildContext context, AppProvider provider) {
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
                    content: Text('Visit ended successfully'),
                  ),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error.toString())),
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

  Widget _buildWaitressTimingInfo(Visit visit, List<Waitress> waitresses) {
    final activeAssignments = visit.activeWaitressAssignments;
    
    if (activeAssignments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: activeAssignments.map((assignment) {
        final waitress = waitresses.firstWhere(
          (w) => w.id == assignment.waitressId,
          orElse: () => Waitress.create(name: 'Unknown'),
        );
        
        final duration = assignment.duration;
        final hours = duration.inHours;
        final minutes = duration.inMinutes % 60;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            '${waitress.name}: ${hours}h ${minutes}m',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        );
      }).toList(),
    );
  }
}
