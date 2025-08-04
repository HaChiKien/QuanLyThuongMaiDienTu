import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../utils/constants/enums.dart';
import '../models/order_model.dart';

class OrderRepository extends GetxController {
  static OrderRepository get instance => Get.find();

  final _db = FirebaseFirestore.instance;

  Future<List<OrderModel>> fetchAllOrders() async {
    try {
      final result = await _db.collectionGroup('Orders').get();

      return result.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw 'Có lỗi xảy ra khi tải đơn hàng: $e';
    }
  }

  Future<void> saveOrder(OrderModel order, String userId) async {
    try {
      await _db
          .collection('Users')
          .doc(userId)
          .collection('Orders')
          .add(order.toJson());
    } catch (e) {
      throw 'Thi thoảng sẽ có lỗi, vui lòng đợi trong giây lát';
    }
  }

  Future<List<OrderModel>> fetchOrdersByUser(String userId) async {
    try {
      final snapshot = await _db
          .collection('Users')
          .doc(userId)
          .collection('Orders')
          .get();

      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw 'Không thể tải đơn hàng của người dùng: $e';
    }
  }

  Future<void> updateOrderStatus({
    required String userId,
    required String orderId,
    required OrderStatus newStatus,
  }) async {
    try {
      final statusValue = newStatus.name;

      // Tìm document có field "id" == orderId
      final querySnapshot = await _db
          .collection('Users')
          .doc(userId)
          .collection('Orders')
          .where('id', isEqualTo: orderId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw 'Không tìm thấy đơn hàng với id: $orderId';
      }

      final docId = querySnapshot.docs.first.id;

      // Cập nhật trạng thái
      await _db
          .collection('Users')
          .doc(userId)
          .collection('Orders')
          .doc(docId)
          .update({'status': 'OrderStatus.'+statusValue}); // chỉ cần status name

    } catch (e) {
      print('🔥 Lỗi khi cập nhật trạng thái: $e');
      throw 'Không thể cập nhật trạng thái đơn hàng: $e';
    }
  }



}
