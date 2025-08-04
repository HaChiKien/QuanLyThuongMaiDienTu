import 'package:flutter/material.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import '../../../../models/order_model.dart';

class OrderItemsTable extends StatelessWidget {
  final OrderModel order;

  const OrderItemsTable({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Đơn hàng',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1), // Mã SP
                1: FlexColumnWidth(3), // Sản phẩm
                2: FlexColumnWidth(1), // Số lượng
                3: FlexColumnWidth(2), // Thành tiền
              },
              border: TableBorder.all(color: Colors.grey.shade300),
              children: [
                const TableRow(
                  decoration: BoxDecoration(color: Color(0xFFF3F3F3)),
                  children: [
                    Padding(
                        padding: EdgeInsets.all(8), child: Text('Mã SP')),
                    Padding(
                        padding: EdgeInsets.all(8), child: Text('Sản phẩm')),
                    Padding(
                        padding: EdgeInsets.all(8), child: Text('Số lượng')),
                    Padding(
                        padding: EdgeInsets.all(8), child: Text('Thành tiền')),
                  ],
                ),
                for (var item in order.items)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(item.productId),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                              () {
                            final variationText =
                            item.selectedVariation?.entries
                                .map((e) => '${e.key}: ${e.value}')
                                .join(', ');
                            return variationText != null &&
                                variationText.isNotEmpty
                                ? '${item.title}\n$variationText'
                                : item.title;
                          }(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${item.quantity}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          '${THelperFunctions.formatNumber(item.price * item.quantity)},000đ',
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
