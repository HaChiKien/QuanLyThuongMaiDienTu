import 'package:ecommerce_admin_panel/features/screens/customers/widget/widget_con/customer_info_card.dart';
import 'package:ecommerce_admin_panel/features/screens/customers/widget/widget_con/order_table.dart';
import 'package:ecommerce_admin_panel/features/screens/customers/widget/widget_con/shipping_address_card.dart';
import 'package:ecommerce_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../models/order_model.dart';
import '../../../models/user_model.dart';
import '../../../controllers/order_controller.dart';
import '../../../controllers/user_controller.dart';


class CustomerDetailPage extends StatefulWidget {
  final String userId;
  const CustomerDetailPage({super.key, required this.userId});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  final orderController = Get.put(OrderController());
  final userController = Get.find<UserController>();

  UserModel? user;
  bool isUserLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final fetchedUser = await userController.fetchUserById(widget.userId);
    if (fetchedUser != null) {
      setState(() {
        user = fetchedUser;
        isUserLoading = false;
      });
      await orderController.fetchOrdersByUser(widget.userId);
    } else {
      setState(() {
        isUserLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isUserLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (user == null) return const Scaffold(body: Center(child: Text("Không tìm thấy người dùng.")));

    return Scaffold(
      appBar: AppBar(title: const Text("Chi tiết khách hàng")),
      body: Obx(() {
        if (orderController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = orderController.userOrders;

        final sortedOrders = List<OrderModel>.from(orders);
        sortedOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate)); // Giảm dần theo ngày

        return SingleChildScrollView(
          padding: const EdgeInsets.only(right: 24,left: 24, top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomerInfoCard(user: user!),
              const SizedBox(height: 16),
              if (orders.isEmpty)
                const Text("Không có đơn hàng nào."),
              if (orders.isNotEmpty) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cột trái: Thông tin + địa chỉ giao hàng, bọc trong Card
                    Expanded(
                      flex: 3,
                      child: Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("🛒 Đơn hàng đầu tiên: ${sortedOrders.last.formatterOrderDate}"),
                              Text("🛒 Đơn hàng gần nhất: ${sortedOrders.first.formatterOrderDate}"),
                              Text("💰 Giá trị đơn hàng trung bình: ${THelperFunctions.formatNumber((_averageOrderValue(sortedOrders)))},000đ"),
                              const SizedBox(height: 16),
                              ShippingAddressCard(orders: orders),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Cột phải: Bảng đơn hàng
                    Expanded(
                      flex: 4,
                      child: Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: OrderTable(orders: orders),
                        ),
                      ),
                    ),

                  ],
                ),


              ],
            ],
          ),
        );
      }),
    );
  }

  double _averageOrderValue(List<OrderModel> orders) {
    final total = orders.fold(0.0, (sum, order) => sum + order.totalAmount);
    return orders.isNotEmpty ? total / orders.length : 0.0;
  }

}
