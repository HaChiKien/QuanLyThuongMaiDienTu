import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../utils/popups/loaders.dart';
import '../models/product_model.dart';
import '../repository/product_repository.dart';

class ProductController extends GetxController {
  static ProductController get instance => Get.find();

  final products = <ProductModel>[].obs;          // Danh sách sản phẩm gốc
  final searchResults = <ProductModel>[].obs;     // Danh sách kết quả tìm kiếm
  final paginatedProducts = <ProductModel>[].obs; // Danh sách sản phẩm trang hiện tại

  RxInt sortColumnIndex = 0.obs;
  RxBool isAscending = true.obs;
  RxInt currentPage = 1.obs;
  final NumberFormat currencyFormatter = NumberFormat('#,###');

  var selectedProducts = <String>{}.obs; // dùng Set hoặc List đều được


  final int productsPerPage = 8;

  StreamSubscription<QuerySnapshot>? _productsStream;

  @override
  void onInit() {
    super.onInit();
    _listenToProductsRealtime();
    // Không cần gọi fetchProducts() nữa vì đã có stream realtime
  }

  @override
  void onClose() {
    _productsStream?.cancel();
    super.onClose();
  }

  void _listenToProductsRealtime() {
    _productsStream = FirebaseFirestore.instance
        .collection('Products')
        .snapshots()
        .listen((snapshot) {
      final productList = snapshot.docs.map((doc) => ProductModel.fromSnapshot(doc)).toList();

      products.assignAll(productList);
      searchResults.assignAll(productList);

      // Reset trang khi dữ liệu thay đổi
      currentPage.value = 1;

      _updatePaginatedProducts();
    }, onError: (error) {
      TLoaders.errorSnackBar(title: "Lỗi realtime", message: error.toString());
    });
  }

  Future<void> saveProduct(ProductModel product) async {
    try {
      await ProductRepository.instance.saveProduct(product);
      // Nếu lưu thành công, Firestore stream sẽ tự update products
      Get.snackbar('Thành công', 'Đã lưu thành công sản phẩm.',
          snackPosition: SnackPosition.TOP);
    } catch (e) {
      TLoaders.errorSnackBar(title: "Lỗi", message: e.toString());
    }
  }

  String formatPrice(double price) {
    return '${currencyFormatter.format(price)},000đ';
  }

  void _updatePaginatedProducts() {
    final start = (currentPage.value - 1) * productsPerPage;
    final end = (start + productsPerPage) > searchResults.length ? searchResults.length : (start + productsPerPage);

    paginatedProducts.assignAll(searchResults.sublist(start, end));
  }

  void searchProductsByName(String query) {
    currentPage.value = 1;

    if (query.isEmpty) {
      searchResults.assignAll(products);
    } else {
      final filtered = products.where((p) => p.title.toLowerCase().contains(query.toLowerCase())).toList();
      searchResults.assignAll(filtered);
    }
    _updatePaginatedProducts();
  }

  void sort<T>(Comparable<T> Function(ProductModel p) getField, int columnIndex, bool ascending) {
    isAscending.value = ascending;
    sortColumnIndex.value = columnIndex;

    searchResults.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending ? Comparable.compare(aValue, bValue) : Comparable.compare(bValue, aValue);
    });

    _updatePaginatedProducts();
  }

  Future<void> deleteSelectedProducts(Set<String> selectedIds) async {
    try {
      for (var id in selectedIds) {
        await FirebaseFirestore.instance.collection('Products').doc(id).delete();
      }

      Get.snackbar('Thành công', 'Đã xóa ${selectedIds.length} sản phẩm.',
          snackPosition: SnackPosition.TOP);
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể xóa sản phẩm: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  int get totalPages => (searchResults.length / productsPerPage).ceil();

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
      _updatePaginatedProducts();
    }
  }

  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
      _updatePaginatedProducts();
    }
  }
}
