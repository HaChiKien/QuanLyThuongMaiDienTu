import 'package:flutter/material.dart';
import 'weekly_sales_chart.dart'; // import widget ở bước 2

class WeeklySalesCard extends StatelessWidget {
  const WeeklySalesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 6));
    final endDate = now;

    String formatDate(DateTime date) {
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}";
    }

    final rangeText = "${formatDate(startDate)} - ${formatDate(endDate)}";

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Doanh số hàng tuần",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  rangeText,
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: WeeklySalesChart()),
          ],
        ),
      ),
    );
  }
}

