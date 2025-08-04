import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_admin_panel/features/controllers/product_controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../../controllers/user_controller.dart';
import '../../../controllers/time_controller.dart';  // import thêm

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final userController = Get.put(UserController());
    final timeController = Get.put(TimeController()); // khởi tạo controller time

    return Obx(() {
      final user = userController.user.value;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Xin chào Admin",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Text(
                  timeController.currentDateTime.value,  // dùng giá trị realtime ở đây
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),

          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: CachedNetworkImageProvider(
                      user.profilePicture.isNotEmpty
                          ? user.profilePicture
                          : 'https://example.com/default-avatar.png',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 50),
            ],
          ),
        ],
      );
    });
  }
}
