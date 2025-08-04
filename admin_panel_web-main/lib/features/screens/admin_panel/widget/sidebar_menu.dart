import 'package:ecommerce_admin_panel/features/controllers/menu_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/image_strings.dart';
import '../../../controllers/user_controller.dart';

class SidebarMenu extends StatelessWidget {
  const SidebarMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final menuController = Get.put(MenuWebController());

    return Container(
      width: 240,
      height: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 65, left: 65, bottom: 20),
            child: Image(
              image: AssetImage(TImages.darkAppLogo),
              height: 70,
            ),
          ),

          Text("MENU", style: TextStyle(fontSize: 14, color: Colors.grey,fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          // Menu items
          _buildMenuItem(menuController , Icons.dashboard, "Tổng quan"),
          // _buildMenuItem(menuController , Icons.photo, "Ảnh"),
          // _buildMenuItem(menuController , Icons.image, "Banners"),
          _buildMenuItem(menuController , Icons.shopping_bag, "Sản phẩm"),
          _buildMenuItem(menuController, Icons.receipt, "Đơn hàng"),
          // _buildMenuItem(menuController , Icons.category, "Danh mục"),
          // _buildMenuItem(menuController, Icons.branding_watermark, "Thương hiệu"),
          _buildMenuItem(menuController, Icons.people, "Khách hàng"),
          // _buildMenuItem(menuController, Icons.card_giftcard, "Mã giảm giá"),

          const Divider(),
          Text("Khác", style: TextStyle(fontSize: 14, color: Colors.grey,fontWeight: FontWeight.bold)),

          _buildMenuItem(menuController, Icons.settings, "Cài đặt"),
          _buildMenuItem(menuController, Icons.logout, "Đăng xuất"),
        ],
      ),
    );
  }

  Widget _buildMenuItem(MenuWebController controller, IconData icon, String title) {
    return Obx(() {
      final isSelected = controller.selectedMenu.value == title;

      return InkWell(
        onTap: () {
          if (title == "Đăng xuất") {
            Get.dialog(
              AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: Row(
                  children: const [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text("Xác nhận đăng xuất"),
                  ],
                ),
                content: const SizedBox(
                  width: 300,
                  child: Text(
                    "Bạn có chắc chắn muốn đăng xuất khỏi hệ thống?",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text("Hủy", style: TextStyle(color: Colors.black)),
                  ),
                  SizedBox(width: 30,),
                  ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      Get.find<UserController>().logout();
                    },
                    icon: const Icon(Icons.logout, color: Colors.white,),
                    label: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                  ),
                ],
              ),
              barrierDismissible: false,
            );
          } else {
            controller.selectMenu(title);
          }
        },


        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.shade100 : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: isSelected ? Colors.blue : Colors.black54),
              const SizedBox(width: 12),
              Text(title, style: TextStyle(fontSize: 14, color: isSelected ? Colors.blue : Colors.black)),
            ],
          ),
        ),
      );
    });
  }



}
