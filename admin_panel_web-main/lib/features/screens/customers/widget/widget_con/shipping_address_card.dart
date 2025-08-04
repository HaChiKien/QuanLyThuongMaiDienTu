import 'package:flutter/material.dart';
import '../../../../models/order_model.dart';

class ShippingAddressCard extends StatelessWidget {
  final List<OrderModel> orders;
  const ShippingAddressCard({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    // Lấy danh sách địa chỉ duy nhất từ các đơn hàng
    final uniqueAddresses = orders
        .map((o) => o.address)
        .where((a) => a != null)
        .toSet()
        .toList();

    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("📦 Danh sách địa chỉ giao hàng", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (uniqueAddresses.isEmpty)
              Padding(
                padding: EdgeInsets.all(10), 
                  child: const Text("Không có địa chỉ nào.")),
            for (var i = 0; i < uniqueAddresses.length; i++) ...[
              Padding(
                padding: EdgeInsets.only(left: 10),
                child: Text("Địa chỉ ${i + 1}:",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Text("Tên người nhận: ${uniqueAddresses[i]?.name ?? ''}")),
              Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Text("Quốc gia: ${uniqueAddresses[i]?.country ?? ''}")),
              Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Text("Số điện thoại: ${uniqueAddresses[i]?.phoneNumber ?? ''}")),
              Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Text("Địa chỉ: ${uniqueAddresses[i]?.toString() ?? ''}")),
              const Divider(height: 24),
            ],
          ],
    );
  }
}
