import 'package:ecommerce_admin_panel/features/screens/customers/customers.dart';
import 'package:ecommerce_admin_panel/features/screens/dashboard/dashboard.dart';
import 'package:ecommerce_admin_panel/features/screens/order_screen/order_screen.dart';
import 'package:ecommerce_admin_panel/features/screens/product/product_list_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/menu_controller.dart';
import 'widget/sidebar_menu.dart';
import 'widget/dashboard_widget.dart';


class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final menuController = Get.put(MenuWebController());

    if (menuController.selectedMenu.value.isEmpty) {
      menuController.selectedMenu.value = 'Tổng quan';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: Row(
        children: [
          const SidebarMenu(),
          Expanded(
            child: Column(
              children: [
                SizedBox(height: 10,),
                const DashboardHeader(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Obx(() {
                      switch (menuController.selectedMenu.value) {
                        case 'Sản phẩm':
                          return const ProductListPage();
                        case 'Tổng quan':
                          return DashboardPage();
                        case 'Khách hàng':
                          return CustomersPage();
                        case 'Đơn hàng':
                          return OrdersScreen();
                        default:
                          return const Center(
                            child: Text(
                              'Xin chào admin!',
                              style: TextStyle(fontSize: 24),
                            ),
                          );
                      }
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
