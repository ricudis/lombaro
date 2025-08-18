import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Dialog to display a detailed bill summary for a visit
class BillSummaryDialog extends StatelessWidget {
  final Visit visit;
  final Pub pub;
  final List<Hostess> hostesses;

  const BillSummaryDialog({
    super.key,
    required this.visit,
    required this.pub,
    required this.hostesses,
  });

  @override
  Widget build(BuildContext context) {
    final isCompletedVisit = visit.endTime != null;

    return AlertDialog(
      title: Text(
        isCompletedVisit ? 'Visit Complete - Bill Summary' : 'Bill Summary',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pub and visit info
              _buildPubInfo(),
              const SizedBox(height: 16),

              // Orders breakdown
              _buildOrdersSection(),
              const SizedBox(height: 16),

              // Hostess time breakdown
              if (visit.activeHostessIds.isNotEmpty ||
                  visit.hostessTimeOrders.isNotEmpty) ...[
                _buildHostessTimeBreakdown(),
                const SizedBox(height: 16),
              ],

              // Totals
              _buildTotals(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isCompletedVisit ? 'Done' : 'Close'),
        ),
      ],
    );
  }

  Widget _buildPubInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pub.name,
              style: const TextStyle(
                fontSize: 18,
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
            const SizedBox(height: 8),
            Text(
              'Start: ${Formatters.formatDateTime(visit.startTime)}',
              style: const TextStyle(fontSize: 12),
            ),
            if (visit.endTime != null) ...[
              const SizedBox(height: 4),
              Text(
                'End: ${Formatters.formatDateTime(visit.endTime!)}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
            Text(
              'Duration: ${Formatters.formatDuration(visit.duration)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Orders',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (visit.orders
            .expand((order) => order.items)
            .where((item) => item.category != ItemCategory.hostessTime)
            .isEmpty)
          const Center(
            child: Text(
              'No orders',
              style: TextStyle(
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          ...visit.orders.expand((order) {
            final hostess = hostesses.firstWhere(
              (h) => h.id == order.hostessId,
              orElse: () => Hostess.create(name: 'Unknown'),
            );

            return order.items
                .where((item) => item.category != ItemCategory.hostessTime)
                .map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getCategoryColor(item.category),
                    child: Icon(
                      _getCategoryIcon(item.category),
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (order.hostessId.isNotEmpty &&
                          (item.category == ItemCategory.hostessDrink ||
                              item.category == ItemCategory.hostessTip))
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.category == ItemCategory.hostessDrink
                                ? Colors.pink[100]
                                : Colors.green[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            hostess.name,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: item.category == ItemCategory.hostessDrink
                                  ? Colors.pink[800]
                                  : Colors.green[800],
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Text(
                    '${Formatters.formatDateTime(order.timestamp)} • ${item.quantity}x @ ${Formatters.formatCurrency(item.price)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    Formatters.formatCurrency(item.totalCost),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            });
          }),
      ],
    );
  }

  Widget _buildHostessTimeBreakdown() {
    // Get unique hostess IDs from both hostess time orders and active hostesses
    final hostessIds = <String>{};
    hostessIds.addAll(visit.hostessTimeOrders.map((order) => order.hostessId));
    hostessIds.addAll(visit.activeHostessIds);

    if (hostessIds.isEmpty) {
      return const SizedBox.shrink();
    }

    // Create data for each hostess
    final hostessTimeData = hostessIds.map((hostessId) {
      final hostess = hostesses.firstWhere(
        (h) => h.id == hostessId,
        orElse: () => Hostess.create(name: 'Unknown'),
      );
      final duration = visit.getHostessDuration(hostessId);
      final cost = pub.usesTieredPricing 
          ? pub.calculateTieredServiceCost(duration)
          : pub.calculateServiceCost(duration);

      return {
        'hostess': hostess,
        'duration': duration,
        'cost': cost,
      };
    }).toList();

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hostess Time Breakdown',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...hostessTimeData.map((data) {
              final hostess = data['hostess'] as Hostess;
              final duration = data['duration'] as Duration;
              final cost = data['cost'] as double;
              final hours = duration.inHours;
              final minutes = duration.inMinutes % 60;
              final isActive =
                  visit.isActive && visit.activeHostessIds.contains(hostess.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hostess.name,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          if (isActive) ...[
                            Text(
                              'Active',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${hours}h ${minutes}m',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          Formatters.formatCurrency(cost),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTotals() {
    final orderCost = visit.totalOrderCost;
    final hostessCost = visit.calculateHostessCost(pub);
    final totalBill = visit.calculateTotalBill(pub);

    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Orders Total:'),
                Text(Formatters.formatCurrency(orderCost)),
              ],
            ),
            if (hostessCost > 0) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Hostess Time:'),
                  Text(Formatters.formatCurrency(hostessCost)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tip:'),
                Text(Formatters.formatCurrency(visit.tip)),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Bill:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  Formatters.formatCurrency(totalBill),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
}
