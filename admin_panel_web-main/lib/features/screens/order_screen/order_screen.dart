import 'package:ecommerce_admin_panel/features/screens/order_screen/widget/order_detail_screen.dart';
import 'package:ecommerce_admin_panel/features/screens/order_screen/widget/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../../controllers/order_controller.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        title: const Text(
          "Đơn hàng",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: "Tìm kiếm đơn hàng theo ID",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: controller.filterOrders,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.paginatedOrders.isEmpty) {
                  return const Center(child: Text('Không có đơn hàng.'));
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final tableWidth = constraints.maxWidth;

                    final idWidth = tableWidth * 0.15;
                    final dateWidth = tableWidth * 0.20;
                    final itemWidth = tableWidth * 0.15;
                    final statusWidth = tableWidth * 0.15;
                    final amountWidth = tableWidth * 0.15;

                    return SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: DataTable(
                        showCheckboxColumn: false,
                        columnSpacing: 16,
                        sortColumnIndex: controller.sortColumnIndex,
                        sortAscending: controller.isAscending,
                        columns: [
                          DataColumn(
                            label: const Text('Mã đơn'),
                            onSort: (columnIndex, ascending) {
                              controller.onSort<String>(columnIndex, ascending, (order) => order.id);
                            },
                          ),
                          DataColumn(
                            label: const Text('Ngày'),
                            onSort: (columnIndex, ascending) {
                              controller.onSort<DateTime>(
                                  columnIndex, ascending, (order) => order.orderDate);
                            },
                          ),
                          DataColumn(
                            label: const Text('Sản phẩm'),
                            onSort: (columnIndex, ascending) {
                              controller.onSort<int>(
                                  columnIndex, ascending, (order) => order.items.length);
                            },
                          ),
                          DataColumn(
                            label: Text('Trạng thái'),
                          ),
                          DataColumn(
                            label: Text(''),
                          ),
                          DataColumn(
                            label: const Text('Tổng đơn'),
                            onSort: (columnIndex, ascending) {
                              controller.onSort<double>(
                                  columnIndex, ascending, (order) => order.totalAmount);
                            },
                          ),
                        ],
                        rows: controller.paginatedOrders.map((order) {
                          return DataRow(
                            onSelectChanged: (selected) async {
                              if (selected == true) {
                                final user = await controller.getUserById(order.userId);
                                final result = await Get.to(() => OrderDetailsScreen(order: order, user: user));
                                if (result == true) {
                                  await controller.refreshOrders();
                                }
                              }
                            },

                            cells: [
                              DataCell(SizedBox(
                                  width: idWidth,
                                  child: Text(order.id.substring(0, 8)))),
                              DataCell(SizedBox(
                                  width: dateWidth,
                                  child: Text(order.formatterOrderDate))),
                              DataCell(SizedBox(
                                  width: itemWidth,
                                  child: Text('${order.items.length} sản phẩm'))),
                              DataCell(SizedBox(
                                  width: 150,
                                  child: StatusBadge(status: order.status))),
                              DataCell(SizedBox(
                                  width: 50,
                                  child: Text(''))),
                              DataCell(SizedBox(
                                  width: amountWidth,
                                  child: Text('${THelperFunctions.formatNumber(order.totalAmount)},000đ'))),
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: controller.previousPage,
                ),
                Obx(() =>
                    Text('${controller.currentPage.value} / ${controller.totalPages}')),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: controller.nextPage,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
