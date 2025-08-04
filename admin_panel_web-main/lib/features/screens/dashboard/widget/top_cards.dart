import 'package:ecommerce_admin_panel/features/controllers/user_controller.dart';
import 'package:ecommerce_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';  // <-- import
import '../../../controllers/order_controller.dart';
import 'dashboard_card.dart';

class TopCards extends StatelessWidget {
  const TopCards({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());
    final userController = Get.put(UserController());
    final allUser = userController.fetchAllUsers();

    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        DashboardCard(
          title: "Tổng doanh số",
          value: "${THelperFunctions.formatNumber(controller.totalSpent)},000đ",
        ),
        SizedBox(width: 10),
        DashboardCard(
          title: "Giá trị đơn hàng trung bình",
          value: "${THelperFunctions.formatNumber(controller.averageOrderValue)},000đ",
        ),
        SizedBox(width: 10),
        DashboardCard(
          title: "Tổng số đơn đặt hàng",
          value: controller.orders.length.toString(),
        ),
        SizedBox(width: 10),
        DashboardCard(
          title: "Khách hàng",
          value: (userController.totalVisitors+1).toString(),
        ),
      ],
    ));
  }
}
