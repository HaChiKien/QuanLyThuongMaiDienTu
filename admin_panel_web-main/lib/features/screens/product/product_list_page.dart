import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/product_controller.dart';
import '../create_product/create_product.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductController());

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        title: const Text(
          "Sản phẩm",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: controller.searchProductsByName,
                  decoration: InputDecoration(
                    labelText: 'Tìm kiếm sản phẩm',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10, right: 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.to(() => const CreateProductPage());
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm sản phẩm'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.products.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final products = controller.paginatedProducts;

                  if (products.isEmpty) {
                    return const Center(child: Text("Không tìm thấy sản phẩm nào."));
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: constraints.maxWidth),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: Obx(
                                  () => DataTable(
                                sortAscending: controller.isAscending.value,
                                sortColumnIndex: controller.sortColumnIndex.value,
                                columnSpacing: 24,
                                columns: [
                                  const DataColumn(
                                    label: SizedBox(
                                      width: 40,
                                      child: Text(''), // cột checkbox nhỏ thôi
                                    ),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 250,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text('Sản phẩm'),
                                      ),
                                    ),
                                    onSort: (i, asc) => controller.sort(
                                            (p) => p.title.toLowerCase(), i, asc),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 100,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text('Số lượng'),
                                      ),
                                    ),
                                    onSort: (i, asc) =>
                                        controller.sort((p) => p.stock, i, asc),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 150,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text('Thương hiệu'),
                                      ),
                                    ),
                                    onSort: (i, asc) => controller.sort(
                                            (p) => p.brand?.name.toLowerCase() ?? '', i, asc),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 100,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text('Giá'),
                                      ),
                                    ),
                                    onSort: (i, asc) =>
                                        controller.sort((p) => p.price, i, asc),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 150,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text('Ngày'),
                                      ),
                                    ),
                                    onSort: (i, asc) => controller.sort(
                                            (p) => p.date ?? DateTime(2000), i, asc),
                                  ),
                                  const DataColumn(
                                    label: SizedBox(
                                      width: 40,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(''),
                                      ),
                                    ),
                                  ),
                                ],
                                rows: products.map((product) {
                                  return DataRow(cells: [
                                    DataCell(
                                      SizedBox(
                                        width: 40,
                                        child: Obx(() => Checkbox(
                                          value: controller.selectedProducts
                                              .contains(product.id),
                                          onChanged: (isChecked) {
                                            if (isChecked == true) {
                                              controller.selectedProducts
                                                  .add(product.id);
                                            } else {
                                              controller.selectedProducts
                                                  .remove(product.id);
                                            }
                                          },
                                        )),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 250,
                                        child: Row(
                                          children: [
                                            Image.network(product.thumbnail,
                                                width: 40, height: 40),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(product.title,
                                                    overflow:
                                                    TextOverflow.ellipsis),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 100,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(product.stock.toString()),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 150,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child:
                                          Text(product.brand?.name ?? "N/A"),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 100,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(controller.formatPrice(product.price)),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 150,
                                        child: Text(
                                          product.date != null
                                              ? DateFormat('dd/MM/yyyy - HH:mm')
                                              .format(product.date!)
                                              : 'N/A',
                                        ),
                                      ),
                                    ),
                                    const DataCell(
                                      SizedBox(
                                        width: 40,
                                        child: SizedBox.shrink(),
                                      ),
                                    ),
                                  ]);
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              Obx(() => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: controller.previousPage,
                    ),
                    Text(
                      'Trang ${controller.currentPage.value} / ${controller.totalPages}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: controller.nextPage,
                    ),
                  ],
                ),
              ))
            ],
          ),

          Obx(() => controller.selectedProducts.isNotEmpty
              ? Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: () {
                Get.defaultDialog(
                  title: 'Xác nhận',
                  middleText:
                  'Bạn có chắc muốn xóa ${controller.selectedProducts.length} sản phẩm đã chọn?',
                  textCancel: 'Hủy',
                  textConfirm: 'Xóa',
                  confirmTextColor: Colors.white,
                  onConfirm: () {
                    Get.back();
                    controller.deleteSelectedProducts(controller.selectedProducts);
                  },
                );
              },
              tooltip: 'Xóa các sản phẩm đã chọn',
              child: const Icon(
                Icons.delete,
                color: Colors.red,
                size: 30,
              ),
            ),
          )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
}
