import 'package:flutter/material.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import '../../../../models/order_model.dart';

class OrderTotalsSection extends StatelessWidget {
  final OrderModel order;

  const OrderTotalsSection({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Tổng thu: ${THelperFunctions.formatNumber(order.totalAmount)},000đ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
