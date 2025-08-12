import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Dialog for displaying the complete bill summary
class BillSummaryDialog extends StatelessWidget {
  final Visit visit;
  final Pub pub;
  final List<Waitress> waitresses;

  const BillSummaryDialog({
    super.key,
    required this.visit,
    required this.pub,
    required this.waitresses,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bill Summary',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pub and visit info
            Card(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Start: ${Formatters.formatDateTime(visit.startTime)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (visit.endTime != null)
                          Text(
                            'End: ${Formatters.formatDateTime(visit.endTime!)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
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
            ),
            const SizedBox(height: 16),

            // Orders breakdown
            const Text(
              'Orders',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: visit.orders.isEmpty
                  ? const Center(
                      child: Text('No orders'),
                    )
                  : ListView.builder(
                      itemCount: visit.orders.length,
                      itemBuilder: (context, index) {
                        final order = visit.orders[index];
                        final waitress = waitresses.firstWhere(
                          (w) => w.id == order.waitressId,
                          orElse: () => Waitress.create(
                            name: 'Unknown',
                          ),
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ExpansionTile(
                            title: Text(
                              'Order ${index + 1} - ${waitress.name}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${Formatters.formatDateTime(order.timestamp)} • ${Formatters.formatCurrency(order.totalCost)}',
                            ),
                            children: order.items.map((item) {
                              return ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 12,
                                  backgroundColor: _getCategoryColor(item.category),
                                  child: Text(
                                    Formatters.getCategoryIcon(item.category.name),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                title: Text(item.name),
                                subtitle: Text(
                                  '${Formatters.formatTime(item.timestamp)} • ${item.quantity}x @ ${Formatters.formatCurrency(item.price)}',
                                ),
                                trailing: Text(
                                  Formatters.formatCurrency(item.totalCost),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 16),

            // Waitress assignments summary
            if (visit.waitressAssignments.isNotEmpty) ...[
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Waitress Assignments',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...visit.waitressAssignments.map((assignment) {
                        final waitress = waitresses.firstWhere(
                          (w) => w.id == assignment.waitressId,
                          orElse: () => Waitress.create(name: 'Unknown'),
                        );
                        
                        final duration = assignment.duration;
                        final hours = duration.inHours;
                        final minutes = duration.inMinutes % 60;
                        final status = assignment.isActive ? 'Active' : 'Completed';
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${waitress.name} ($status)',
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              Text(
                                '${hours}h ${minutes}m',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Totals
            Card(
              color: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTotalRow('Subtotal', visit.totalOrderCost),
                    if (visit.tip > 0) ...[
                      const SizedBox(height: 8),
                      _buildTotalRow('Tip', visit.tip),
                    ],
                    const Divider(),
                    _buildTotalRow(
                      'Total',
                      visit.totalBill,
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          Formatters.formatCurrency(amount),
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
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
} 