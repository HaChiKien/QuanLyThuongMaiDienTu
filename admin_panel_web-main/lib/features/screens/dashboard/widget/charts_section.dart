import 'package:flutter/material.dart';
import 'weekly_sales_card.dart';
import 'orders_status_card.dart';

class ChartsSection extends StatelessWidget {
  const ChartsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          const Expanded(flex: 2, child: WeeklySalesCard()),
          const SizedBox(width: 13),
          Expanded(child: OrdersStatusCard()),
        ],
      ),
    );
  }
}
