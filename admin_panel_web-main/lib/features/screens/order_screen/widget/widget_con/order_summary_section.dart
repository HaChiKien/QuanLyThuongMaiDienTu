import 'package:flutter/material.dart';
import 'package:ecommerce_admin_panel/features/screens/order_screen/widget/status_badge.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import '../../../../../utils/constants/enums.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import '../../../../controllers/order_controller.dart';
import '../../../../models/order_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderSummarySection extends StatefulWidget {
  final OrderModel order;

  const OrderSummarySection({super.key, required this.order});

  @override
  State<OrderSummarySection> createState() => _OrderSummarySectionState();
}

class _OrderSummarySectionState extends State<OrderSummarySection> {
  late OrderStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status;
  }
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _summaryItem('Ngày đặt', widget.order.formatterOrderDate),
            _summaryItem('Số lượng', '${widget.order.items.length} sản phẩm'),

            /// Status with Dropdown
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<OrderStatus>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    icon: const Icon(Icons.arrow_drop_down),
                    style: const TextStyle(
                      height: 0.95,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    items: OrderStatus.values.map((status) {
                      final bgColor = controller.getColorByStatus(status);
                      return DropdownMenuItem<OrderStatus>(
                        value: status,
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          child: Text(
                            controller.getLabelByStatus(status),
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (newStatus) async {
                      if (newStatus != null) {
                        await controller.updateOrderStatus(
                          userId: widget.order.userId,
                          orderId: widget.order.id,
                          newStatus: newStatus,
                        );
                        setState(() {
                          _selectedStatus = newStatus;
                        });
                      }
                    },
                  ),
                )

              ],
            ),
            _summaryItem('Tổng đơn', '${THelperFunctions.formatNumber(widget.order.totalAmount)},000đ'),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value),
      ],
    );
  }
}
