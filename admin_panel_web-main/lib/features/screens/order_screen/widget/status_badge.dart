import 'package:flutter/material.dart';
import '../../../../utils/constants/enums.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    String label;

    switch (status) {
      case OrderStatus.delivered:
        bgColor = Colors.green;
        label = 'Đã giao hàng';
        break;
      case OrderStatus.shipped:
        bgColor = Colors.blue;
        label = 'Đang vận chuyển';
        break;
      case OrderStatus.processing:
        bgColor = Colors.orange;
        label = 'Đang xử lý';
        break;
      case OrderStatus.canceled:
        bgColor = Colors.red;
        label = 'Đã huỷ';
        break;
      case OrderStatus.pending:
        bgColor = Colors.grey;
        label = 'Đang chờ';
      default:
        bgColor = Colors.grey;
        label = 'Không rõ';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: bgColor, fontWeight: FontWeight.w500),
      ),
    );
  }
}
