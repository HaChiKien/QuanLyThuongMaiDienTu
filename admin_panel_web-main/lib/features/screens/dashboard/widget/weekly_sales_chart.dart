import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import '../../../controllers/order_controller.dart';

class WeeklySalesChart extends StatelessWidget {
  WeeklySalesChart({super.key});

  final controller = Get.put(OrderController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sales = controller.weeklySales;

      // Tạo list BarChartRodData cho từng cột (thứ trong tuần)
      final barGroups = sales.entries.map((e) {
        return BarChartGroupData(
          x: e.key,
          barRods: [
            BarChartRodData(
              toY: e.value,
              color: Colors.blue,
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        );
      }).toList();

      return BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          maxY: (sales.values.reduce((a, b) => a > b ? a : b)) + 1,
          barGroups: barGroups,
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                reservedSize: 36,
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'CN'];
                  final index = value.toInt();
                  if (index < 0 || index >= days.length) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(days[index]),
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ),
      );
    });
  }
}
