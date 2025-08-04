import 'package:ecommerce_admin_panel/features/screens/customers/widget/customer_details_page.dart';
import 'package:ecommerce_admin_panel/utils/constants/image_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/user_controller.dart';
import '../../models/user_model.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchAllUsers();
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(title: const Text(
        "Người dùng",
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search bar
            TextField(
              onChanged: controller.filterUsers,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: 'Tìm kiếm người dùng',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),

            // Table
            Expanded(
              child: Obx(() {
                final users = controller.paginatedUsers;

                return users.isEmpty
                    ? const Center(child: Text("Không có người dùng nào."))
                    : LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          showCheckboxColumn: false,
                          columnSpacing: 24,
                          headingRowHeight: 56,
                          dataRowHeight: 72,
                          columns: const [
                            DataColumn(label: Text('Người dùng')),
                            DataColumn(label: Text('Email')),
                            DataColumn(label: Text('Số điện thoại')),
                          ],
                          rows: users.map((user) {
                            return DataRow(
                              onSelectChanged: (_) {
                                Get.to(() => CustomerDetailPage(userId: user.id));
                              },
                              cells: [
                                DataCell(Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundImage: NetworkImage(
                                        (user.profilePicture.isNotEmpty)
                                            ? user.profilePicture
                                            : TImages.lightAppLogo,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(user.fullName),
                                  ],
                                )),
                                DataCell(Text(user.email)),
                                DataCell(Text(user.formattedPhoneNumber)),
                              ],
                            );

                          }).toList(),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            Obx(() {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: controller.previousPage,
                  ),
                  Text(
                    '${controller.currentPage.value} / ${controller.totalPages}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: controller.nextPage,
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
