import 'package:ecommerce_admin_panel/features/screens/order_screen/widget/widget_con/order_items_table.dart';
import 'package:ecommerce_admin_panel/features/screens/order_screen/widget/widget_con/order_summary_section.dart';
import 'package:ecommerce_admin_panel/features/screens/order_screen/widget/widget_con/order_totals_section.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/enums.dart';
import '../../../controllers/order_controller.dart';
import '../../../models/order_model.dart';
import '../../../models/user_model.dart';
import 'widget_con/info_card.dart';


class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;
  final UserModel? user;

  const OrderDetailsScreen({super.key, required this.order, this.user});

  @override
  Widget build(BuildContext context) {

    String formatDateWithExtraDays(DateTime date, int extraDays) {
      final newDate = date.add(Duration(days: extraDays));
      return '${newDate.day.toString().padLeft(2, '0')}/${newDate.month.toString().padLeft(2, '0')}/${newDate.year}';
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(result: true),
        ),
        title: Text('${order.id.substring(0, 8)}'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Cột trái
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OrderSummarySection(order: order),
                    const SizedBox(height: 16),
                    OrderItemsTable(order: order),
                    const SizedBox(height: 16),
                    OrderTotalsSection(order: order),
                  ],
                ),
              ),
              const SizedBox(width: 24),

              /// Cột phải
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    InfoCard(title: 'Khách hàng',content: [
                      if (user != null) ...[
                        CircleAvatar(radius: 30, backgroundImage: NetworkImage(user!.profilePicture)),
                        const SizedBox(height: 8),
                        Text(user!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(user!.email),
                      ] else
                        const Text('Không có thông tin người dùng'),
                    ]),
                    const SizedBox(height: 12),
                    InfoCard(title: 'Địa chỉ nhận hàng', content:[
                      if (order.address != null) ...[
                        Text(order.address!.name ?? ''),
                        Text(order.address!.street ?? ''),
                        Text(order.address!.country ?? ''),
                        Text(' ${order.address!.state ?? ''}, ${order.address!.city ?? ''}'),
                        if (order.address!.phoneNumber != null)
                          Text('Số điện thoại: ${order.address!.phoneNumber}'),
                      ] else
                        const Text('Không có địa chỉ nhận hàng'),
                    ]),
                    const SizedBox(height: 12),
                    InfoCard(
                      title: 'Ngày giao hàng dự kiến',
                      content: [
                        Text(
                          order.deliveryDate != null
                              ? formatDateWithExtraDays(order.deliveryDate!, 3)
                              : 'Không xác định',
                        ),
                      ],
                    ),

                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
