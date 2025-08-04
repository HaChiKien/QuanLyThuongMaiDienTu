import 'package:ecommerce_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';

import '../../../../utils/constants/enums.dart';
import '../../../controllers/order_controller.dart';

class RecentOrdersTable extends StatelessWidget {
  const RecentOrdersTable({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.orders.isEmpty) {
        return const Center(child: Text('Không tìm thấy đơn hàng.'));
      }

      return SizedBox(
        height: 500,
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              sortColumnIndex: controller.sortColumnIndex,
              sortAscending: controller.isAscending,
              columns: [
                DataColumn(
                  label: SizedBox(width: 180, child: const Text('Mã đơn')),
                  onSort: (columnIndex, ascending) {
                    controller.onSort<String>(
                      columnIndex,
                      ascending,
                          (order) => order.id,
                    );
                  },
                ),
                DataColumn(
                  label: SizedBox(width: 180, child: const Text('Ngày')),
                  onSort: (columnIndex, ascending) {
                    controller.onSort<DateTime>(
                      columnIndex,
                      ascending,
                          (order) => order.orderDate,
                    );
                  },
                ),
                DataColumn(
                  label: SizedBox(width: 80, child: const Text('Số lượng')),
                  onSort: (columnIndex, ascending) {
                    controller.onSort<int>(
                      columnIndex,
                      ascending,
                          (order) => order.items.length,
                    );
                  },
                ),
                DataColumn(
                  label: SizedBox(width: 180, child: const Text('Trạng thái')),
                  onSort: (columnIndex, ascending) {
                    controller.onSort<String>(
                      columnIndex,
                      ascending,
                          (order) => order.orderStatusText,
                    );
                  },
                ),
                DataColumn(
                  label: SizedBox(width: 150, child: const Text('Tổng đơn')),
                  onSort: (columnIndex, ascending) {
                    controller.onSort<double>(
                      columnIndex,
                      ascending,
                          (order) => order.totalAmount,
                    );
                  },
                ),
              ],
              rows: controller.orders.map((order) {
                return DataRow(cells: [
                  DataCell(Text(order.id)),
                  DataCell(Text(DateFormat('dd/MM/yyyy - HH:mm').format(order.orderDate))),
                  DataCell(Text(order.items.length.toString())),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(order.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.orderStatusText,
                      style: TextStyle(color: _statusColor(order.status)),
                    ),
                  )),
                  DataCell(Text('${THelperFunctions.formatNumber(order.totalAmount)},000đ')),
                ]);
              }).toList(),
            ),
          ),
        ),
      );
    });
  }

  static Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.shipped:
        return Colors.blue;
      case OrderStatus.processing:
        return Colors.orange;
      case OrderStatus.canceled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}