import 'package:flutter/material.dart';
import 'recent_orders_table.dart';

class RecentOrdersCard extends StatelessWidget {
  const RecentOrdersCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("Đơn hàng", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Expanded(child: RecentOrdersTable()),
            ],
          ),
        ),
      ),
    );
  }
}
