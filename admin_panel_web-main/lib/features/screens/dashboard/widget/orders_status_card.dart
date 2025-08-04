import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/enums.dart';
import '../../../controllers/order_controller.dart';

class OrdersStatusCard extends StatelessWidget {
  OrdersStatusCard({super.key});

  final controller = Get.put(OrderController());

  final Map<OrderStatus, Color> statusColors = {
    OrderStatus.pending: Colors.grey,
    OrderStatus.delivered: Colors.green,
    OrderStatus.shipped: Colors.blue,
    OrderStatus.processing: Colors.orange,
    OrderStatus.canceled: Colors.red,
  };

  final Map<OrderStatus, String> statusLabels = {
    OrderStatus.pending: 'Đang chờ',
    OrderStatus.delivered: 'Đã giao hàng',
    OrderStatus.shipped: 'Đang vận chuyển',
    OrderStatus.processing: 'Đang xử lý',
    OrderStatus.canceled: 'Đã huỷ',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {

      final statusCount = controller.orderStatusCount;

      final total = statusCount.values.fold(0, (a, b) => a + b);

      if (total == 0) {
        return const Center(child: Text("Không có dữ liệu đơn hàng."));
      }

      // Tạo danh sách các phần biểu đồ có giá trị > 0
      final sections = <PieChartSectionData>[];
      final legendItems = <Widget>[];

      statusColors.forEach((status, color) {
        final count = statusCount[status.toString()] ?? 0;
        if (count > 0) {
          sections.add(
            PieChartSectionData(
              value: count.toDouble(),
              color: color,
              title: '',
              radius: 50,
            ),
          );

          legendItems.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "${statusLabels[status]} ($count)",
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        }
      });

      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              SizedBox(
                width: 150,
                height: double.infinity,
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    sectionsSpace: 2,
                    centerSpaceRadius: 30,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: legendItems,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
