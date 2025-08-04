import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/constants/enums.dart';
import '../../utils/popups/loaders.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../repository/order_repository.dart';

class OrderController extends GetxController {
  final orderRepository = OrderRepository.instance;

  var allOrders = <OrderModel>[].obs;
  var orders = <OrderModel>[].obs;
  var userOrders = <OrderModel>[].obs;
  var isLoading = true.obs;

  int? sortColumnIndex;
  bool isAscending = true;
  String _searchKeyword = '';

  final int ordersPerPage = 9;
  final RxInt currentPage = 1.obs;

  List<OrderModel> get paginatedOrders {
    final start = (currentPage.value - 1) * ordersPerPage;
    final end = start + ordersPerPage;
    return orders.sublist(start, end > orders.length ? orders.length : end);
  }

  int get totalPages => (orders.length / ordersPerPage).ceil();

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  void goToPage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage.value = page;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      final fetchedOrders = await orderRepository.fetchAllOrders();
      orders.assignAll(fetchedOrders);
      allOrders.assignAll(fetchedOrders);
    } catch (e) {
      orders.clear();
      allOrders.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchOrdersByUser(String userId) async {
    try {
      isLoading.value = true;
      final fetched = await orderRepository.fetchOrdersByUser(userId);
      userOrders.assignAll(fetched);
    } catch (e) {
      userOrders.clear();
      TLoaders.errorSnackBar(title: 'Lỗi', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void filterOrders(String keyword) {
    _searchKeyword = keyword;
    if (keyword.isEmpty) {
      orders.assignAll(allOrders);
    } else {
      orders.assignAll(allOrders.where((order) =>
          order.id.toLowerCase().contains(keyword.toLowerCase())));
    }
    currentPage.value = 1;
  }

  void onSort<T>(
      int columnIndex, bool ascending, T Function(OrderModel order) getField) {
    sortColumnIndex = columnIndex;
    isAscending = ascending;

    orders.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue as Comparable, bValue as Comparable)
          : Comparable.compare(bValue as Comparable, aValue as Comparable);
    });

    orders.refresh();
  }

  Future<void> refreshOrders() async {
    isLoading.value = true;
    final newOrders = await orderRepository.fetchAllOrders();
    allOrders.assignAll(newOrders);
    filterOrders(_searchKeyword);
    isLoading.value = false;
  }

  Future<UserModel?> getUserById(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .get();
      if (snapshot.exists) {
        return UserModel.fromSnapshot(snapshot);
      }
    } catch (e) {
      debugPrint("Lỗi hiển thị người dùng: $e");
    }
    return null;
  }

  // Hàm lấy danh sách đơn hàng trong tuần từ Thứ 6 tuần trước đến Thứ 5 tuần này
  List<OrderModel> _ordersInCustomWeek(DateTime referenceDay) {
    // Lấy thứ trong tuần hiện tại (Thứ 2 = 1, Chủ nhật = 7)
    final int weekday = referenceDay.weekday;

    // Tính ngày bắt đầu tuần (Thứ 6 tuần trước)
    final startOfWeek = referenceDay.subtract(Duration(days: (weekday + 1) % 7));

    // Ngày kết thúc là 6 ngày sau (Thứ 5)
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return orders.where((order) =>
    order.orderDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
        order.orderDate.isBefore(endOfWeek.add(const Duration(days: 1)))
    ).toList();
  }

// Tổng tiền trong tuần hiện tại (Thứ 6 tuần trước đến Thứ 5 hiện tại)
  double get currentWeekTotal {
    final currentOrders = _ordersInCustomWeek(DateTime.now());
    return currentOrders.fold(0.0, (sum, order) => sum + order.totalAmount);
  }

// Tổng tiền tuần trước (Thứ 6 tuần trước nữa → đến Thứ 5 tuần trước)
  double get previousWeekTotal {
    final lastWeekReference = DateTime.now().subtract(const Duration(days: 7));
    final previousOrders = _ordersInCustomWeek(lastWeekReference);
    return previousOrders.fold(0.0, (sum, order) => sum + order.totalAmount);
  }

// Giá trị trung bình tuần này
  double get currentWeekAverage {
    final ordersThisWeek = _ordersInCustomWeek(DateTime.now());
    if (ordersThisWeek.isEmpty) return 0.0;
    return ordersThisWeek.fold(0.0, (sum, order) => sum + order.totalAmount) / ordersThisWeek.length;
  }

// Giá trị trung bình tuần trước
  double get previousWeekAverage {
    final ordersLastWeek = _ordersInCustomWeek(DateTime.now().subtract(const Duration(days: 7)));
    if (ordersLastWeek.isEmpty) return 0.0;
    return ordersLastWeek.fold(0.0, (sum, order) => sum + order.totalAmount) / ordersLastWeek.length;
  }

// Số đơn hàng tuần này
  int get currentWeekOrderCount => _ordersInCustomWeek(DateTime.now()).length;

// Số đơn hàng tuần trước
  int get previousWeekOrderCount => _ordersInCustomWeek(DateTime.now().subtract(const Duration(days: 7))).length;

  int get currentWeekVisitors {
    final userIds = _ordersInCustomWeek(DateTime.now()).map((e) => e.userId).toSet();
    return userIds.length;
  }

  int get previousWeekVisitors {
    final userIds = _ordersInCustomWeek(DateTime.now().subtract(const Duration(days: 7))).map((e) => e.userId).toSet();
    return userIds.length;
  }

  int get visitorGrowth {
    final current = currentWeekVisitors;
    final previous = previousWeekVisitors;
    if (previous == 0) return current > 0 ? 100 : 0;
    return (((current - previous) / previous) * 100).round();
  }

  double get totalSpent {
    return orders.fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  double get averageOrderValue {
    if (orders.isEmpty) return 0.0;
    return totalSpent / orders.length;
  }

  Map<int, double> get weeklySales {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 6));

    // Tạo map cho 7 ngày trong tuần: Thứ 2 -> CN
    Map<int, double> data = {for (int i = 0; i < 7; i++) i: 0.0};

    for (var order in orders) {
      final orderDate = order.orderDate;
      if (orderDate.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
          orderDate.isBefore(now.add(const Duration(days: 1)))) {
        // orderDate.weekday: Thứ 2 = 1, CN = 7
        final weekdayIndex = orderDate.weekday - 1; // Thứ 2 (1) -> 0, ..., CN (7) -> 6
        data[weekdayIndex] = data[weekdayIndex]! + order.totalAmount;
      }
    }

    return data;
  }

  OrderModel? get latestOrder {
    if (orders.isEmpty) return null;
    return orders.reduce(
            (a, b) => a.orderDate.isAfter(b.orderDate) ? a : b);
  }

  Map<String, int> get orderStatusCount {
    Map<String, int> statusCount = {};
    for (var order in orders) {
      final key = order.status.toString();
      statusCount[key] = (statusCount[key] ?? 0) + 1;
    }
    return statusCount;
  }



  /// Cập nhật trạng thái đơn hàng
  final _orderRepo = OrderRepository.instance;

  Future<void> updateOrderStatus({
    required String userId,
    required String orderId,
    required OrderStatus newStatus,
  }) async {
    try {
      await _orderRepo.updateOrderStatus(
        userId: userId,
        orderId: orderId,
        newStatus: newStatus,
      );
      Get.snackbar('Thành công', 'Đã cập nhật trạng thái đơn hàng');
    } catch (e) {
      Get.snackbar('Lỗi', e.toString());
    }
  }

  Color getColorByStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.shipped:
        return Colors.blue;
      case OrderStatus.processing:
        return Colors.orange;
      case OrderStatus.canceled:
        return Colors.red;
      case OrderStatus.pending:
      default:
        return Colors.grey;
    }
  }

  String getLabelByStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return 'Đã giao hàng';
      case OrderStatus.shipped:
        return 'Đang vận chuyển';
      case OrderStatus.processing:
        return 'Đang xử lý';
      case OrderStatus.canceled:
        return 'Đã huỷ';
      case OrderStatus.pending:
        return 'Đang chờ';
    }
  }
}
