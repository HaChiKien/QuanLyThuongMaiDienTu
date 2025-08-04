import 'package:ecommerce_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/order_model.dart';

class OrderTable extends StatelessWidget {
  final List<OrderModel> orders;
  const OrderTable({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final totalSpent = orders.fold(0.0, (sum, o) => sum + o.totalAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "💵 Tổng chi tiêu: ${THelperFunctions.formatNumber(totalSpent)},000đ trên ${orders.length} đơn hàng",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text("Mã ĐH")),
              DataColumn(label: Text("Ngày đặt")),
              DataColumn(label: Text("Sản phẩm")),
              DataColumn(label: Text("Trạng thái")),
              DataColumn(label: Text("Tổng đơn")),
            ],
            rows: orders.map((order) {
              Color statusColor;
              switch (order.orderStatusText) {
                case 'Đang chờ':
                  statusColor = Colors.grey;
                  break;
                case 'Đang xử lý':
                  statusColor = Colors.orange;
                  break;
                case 'Đang vận chuyển':
                  statusColor = Colors.blue;
                  break;
                case 'Đã giao hàng':
                  statusColor = Colors.green;
                  break;
                case 'Đã hủy':
                  statusColor = Colors.red.shade300;
                  break;
                default:
                  statusColor = Colors.black12;
              }

              return DataRow(cells: [
                DataCell(Text('${order.id.substring(0, 8)}')),
                DataCell(Text(order.formatterOrderDate)),
                DataCell(Text("${order.items.length} sản phẩm")),
                DataCell(Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: statusColor,
                  ),
                  child: Text(
                    order.orderStatusText,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                )),
                DataCell(Text("${THelperFunctions.formatNumber(order.totalAmount)},000đ")),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }
}
