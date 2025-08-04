import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_admin_panel/features/controllers/product_controller.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

import '../../../../utils/constants/colors.dart';
import '../../controllers/brand_controller.dart';
import '../../controllers/category_controller.dart';


class CreateProductPage extends StatefulWidget {
  const CreateProductPage({super.key});

  @override
  State<CreateProductPage> createState() => _CreateProductPageState();
}

class _CreateProductPageState extends State<CreateProductPage> {
  final TextEditingController _productTitleController = TextEditingController();
  final TextEditingController _productDescriptionController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountedPriceController = TextEditingController();
  final TextEditingController _attributeNameController = TextEditingController();
  final TextEditingController _attributesController = TextEditingController();

  String _productType = '';
  String _productTypeNew = '';
  String? imageUrl;

  List<String> brandList = [];
  List<String> categoryList = [];


  @override
  void initState() {
    super.initState();

    // Lấy danh sách Brand
    final brands = BrandController.instance.allBrands;
    brandList = brands.map((b) => b.name).toList();

    // Lấy danh sách Category
    final categories = CategoryController.instance.allCategories;
    categoryList = categories.map((c) => c.name).toList();
  }


  final brand_controller = Get.put(BrandController());
  final category_controller = Get.put(CategoryController());
  final product_controller = Get.put(ProductController());
  String? _selectedBrandId;
  String? _selectedBrandName;
  String? _selectedBrandImage;
  bool? _selectedBrandIsFeatured;
  int? _selectedBrandProductsCount;
  String? _selectedCategoryId;

  final List<Map<String, dynamic>> _addedAttributes = [];
  List<Map<String, dynamic>> _generatedVariants = [];
  final Map<String, dynamic> _productData = {
    'thumbnailUrl': '',
    'additionalImages': <String>[],
  };


  void _addAttribute() {
    final name = _attributeNameController.text.trim();
    final values = _attributesController.text
        .trim()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (name.isNotEmpty && values.isNotEmpty) {
      setState(() {
        _addedAttributes.add({'Name': name, 'Values': values});
        _attributeNameController.clear();
        _attributesController.clear();
      });
    }
  }

  void _removeAttribute(Map<String, dynamic> attr) {
    setState(() {
      _addedAttributes.remove(attr);
    });
  }

  Future<String?> uploadToCloudinary(Uint8List fileBytes, String fileName) async {
    const cloudName = 'dnworllnp'; //
    const uploadPreset = 'unsigned_preset'; //

    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(http.MultipartFile.fromBytes('file', fileBytes, filename: fileName));

    final response = await request.send();

    if (response.statusCode == 200) {
      final res = await http.Response.fromStream(response);
      final data = jsonDecode(res.body);
      return data['secure_url'];
    } else {
      print('Upload thất bại: ${response.statusCode}');
      return null;
    }
  }

  Future<void> _pickAndUploadImage(int index) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      Uint8List fileBytes = await pickedFile.readAsBytes();
      final imageUrl = await uploadToCloudinary(fileBytes, pickedFile.name);

      if (imageUrl != null) {
        setState(() {
          _generatedVariants[index]['Image'] = imageUrl;
        });
        print("Ảnh đã upload lên Cloudinary: $imageUrl");
      }
    }
  }
  Future<void> _pickThumbnailImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      Uint8List fileBytes = await pickedFile.readAsBytes();
      final url = await uploadToCloudinary(fileBytes, 'thumbnail_${pickedFile.name}');

      if (url != null) {
        setState(() {
          _productData['thumbnailUrl'] = url;
        });
      }
    }
  }
  Future<void> _pickMultipleAdditionalImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();

    if (pickedFiles.isNotEmpty) {
      for (var pickedFile in pickedFiles) {
        Uint8List fileBytes = await pickedFile.readAsBytes();
        final url = await uploadToCloudinary(fileBytes, 'additional_${pickedFile.name}');

        if (url != null) {
          setState(() {
            _productData['additionalImages'].add(url);
          });
        }
      }
    }
  }


  String generateRandomId([int length = 10]) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random();
    return String.fromCharCodes(
      Iterable.generate(length, (_) => chars.codeUnitAt(rand.nextInt(chars.length))),
    );
  }


  void _generateVariants() {
    List<List<MapEntry<String, String>>> cartesian = [[]];

    for (var attr in _addedAttributes) {
      final name = attr['Name'];
      final values = List<String>.from(attr['Values']);
      cartesian = [
        for (var combo in cartesian)
          for (var value in values)
            [...combo, MapEntry(name, value)]
      ];
    }

    setState(() {
      _generatedVariants = cartesian.map((entries) {
        final base = {for (var e in entries) e.key: e.value};
        return {
          'Id': generateRandomId(),
          'AttributeValues': base,
          'Image': '',
          'Price': 0.0,
          'SalePrice': 0.0,
          'Stock': 0,
        };
      }).toList();
    });
}

  @override
  void dispose() {
    _productTitleController.dispose();
    _productDescriptionController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    _discountedPriceController.dispose();
    _attributeNameController.dispose();
    _attributesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void createProduct() async {
      try {
        final productTitle = _productTitleController.text.trim();
        final productDescription = _productDescriptionController.text.trim();
        final productType = _productTypeNew; // 'single' hoặc 'variable'

        // ✅ Build brand data map
        Map<String, dynamic> brandData = {
          'Id': _selectedBrandId,
          'Name': _selectedBrandName,
          'Image': _selectedBrandImage,
          'IsFeatured': _selectedBrandIsFeatured ?? true,
          'ProductsCount': _selectedBrandProductsCount ?? 0,
        };

        Map<String, dynamic> productData = {
          'Title': productTitle,
          'Description': productDescription,
          'ProductType': 'ProductType.$productType',
          'SKU': '',
          'Brand': brandData, // ✅ Gán full thông tin brand
          'CategoryId': _selectedCategoryId,
          'Thumbnail': _productData['thumbnailUrl'],
          'Images': _productData['additionalImages'],
          'Date': Timestamp.now(),
        };

        if (productType == 'single') {
          productData.addAll({
            'Stock': int.tryParse(_stockController.text.trim()) ?? 0,
            'Price': double.tryParse(_priceController.text.trim()) ?? 0,
            'SalePrice': double.tryParse(_discountedPriceController.text.trim()) ?? 0,
            'ProductAttributes': [],
            'ProductVariations': [],
          });
        } else if (productType == 'variable') {
          productData.addAll({
            'Stock': int.tryParse(_stockController.text.trim()) ?? 0,
            'Price': double.tryParse(_priceController.text.trim()) ?? 0,
            'SalePrice': double.tryParse(_discountedPriceController.text.trim()) ?? 0,
            'ProductAttributes': _addedAttributes,
            'ProductVariations': _generatedVariants,
          });
        }

        // Thêm sản phẩm vào Firestore
        await FirebaseFirestore.instance.collection('Products').add(productData);
        Get.snackbar(
          'Thành công',
          'Sản phẩm đã được tạo!',
          snackPosition: SnackPosition.TOP,
        );
        Navigator.pop(context);
      } catch (e) {
        Get.snackbar(
          'Lỗi',
          'Tạo sản phẩm thất bại. Vui lòng thử lại!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: Text('Thêm sản phẩm',style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Cột trái
            Expanded(
              flex: 3,
              child: ListView(
                children: [
                  _sectionTitle("Thông tin sản phẩm"),
                  const SizedBox(height: 8),
                  _inputField(
                      "Tên", controller: _productTitleController),
                  const SizedBox(height: 16),
                  _inputField("Tiêu đề", maxLines: 6,
                      controller: _productDescriptionController),
                  const SizedBox(height: 24),

                  _sectionTitle("Số lượng và thông số"),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text("Loại sản phẩm:",
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 16),
                      _radioOption("Đơn"),
                      const SizedBox(width: 8),
                      _radioOption("Đa dạng"),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_productType == 'Đơn')
                    Row(
                      children: [
                        Expanded(child: _inputField(
                            "Số lượng", controller: _stockController)),
                        const SizedBox(width: 16),
                        Expanded(child: _inputField(
                            "Giá", controller: _priceController)),
                        const SizedBox(width: 16),
                        Expanded(child: _inputField("Giá ưu đãi",
                            controller: _discountedPriceController)),
                      ],
                    ),

                  if (_productType == 'Đa dạng') ...[
                    _sectionTitle("Thêm thuộc tính "),
                    SizedBox(height: 8,),
                    Row(
                      children: [
                        Expanded(child: _inputField(
                            "Số lượng", controller: _stockController)),
                        const SizedBox(width: 16),
                        Expanded(child: _inputField(
                            "Giá", controller: _priceController)),
                        const SizedBox(width: 16),
                        Expanded(child: _inputField("Giá ưu đãi",
                            controller: _discountedPriceController)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _inputField("Tên thuộc tính",
                            controller: _attributeNameController)),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: _inputField(
                            "Thuộc tính",
                            controller: _attributesController,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _addAttribute,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 21),
                          ),
                          child: const Text("Thêm"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle("Tất cả thuộc tính"),
                    const SizedBox(height: 8),
                    _addedAttributes.isEmpty
                        ? Container(
                      height: 100,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                          "Không có thuộc tính nào được thêm vào cho sản phẩm này"),
                    )
                        : Column(
                      children: _addedAttributes.map((attr) {
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.black, width: 1),
                          ),
                          color: Colors.white,
                          child: ListTile(
                            title: Text(attr['Name']),
                            subtitle: Text("(${attr['Values'].join(', ')})"),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeAttribute(attr),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    if (_addedAttributes.isNotEmpty) ...[
                      ElevatedButton(
                        onPressed: _generateVariants,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF18A2CD),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("Tạo các biến thể", style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(height: 16),
                      if (_generatedVariants.isNotEmpty) ...[
                        _sectionTitle("Các biến thể được tạo"),
                        const SizedBox(height: 8),
                        Column(
                          children: _generatedVariants
                              .asMap()
                              .entries
                              .map((entry) {
                            int index = entry.key;
                            Map<String, dynamic> variant = entry.value;
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.black), // ✅ Viền
                              ),
                              color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      variant['AttributeValues'].entries.map((
                                          e) => "${e.key}: ${e.value}").join(
                                          " | "),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment
                                          .start,
                                      children: [
                                        // Dòng 1: Add Image
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: InkWell(
                                            onTap: () =>
                                                _pickAndUploadImage(index),
                                            child: Builder(
                                              builder: (context) {
                                                final imageData = variant['Image'];
                                                File? imageFile;

                                                if (imageData is File) {
                                                  imageFile = imageData;
                                                } else
                                                if (imageData is String) {
                                                  imageFile = File(imageData);
                                                }

                                                return Container(
                                                  width: 100,
                                                  height: 100,
                                                  margin: const EdgeInsets.only(
                                                      bottom: 12),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color: Colors.black),
                                                    borderRadius: BorderRadius
                                                        .circular(8),
                                                    image: _generatedVariants[index]['Image'] !=
                                                        null
                                                        ? DecorationImage(
                                                      image: NetworkImage(
                                                          _generatedVariants[index]['Image']),
                                                      fit: BoxFit.cover,
                                                    )
                                                        : null,
                                                  ),
                                                  child: _generatedVariants[index]['Image'] ==
                                                      null
                                                      ? Column(
                                                    mainAxisAlignment: MainAxisAlignment
                                                        .center,
                                                    children: const [
                                                      Icon(
                                                          Icons.image, size: 32,
                                                          color: Colors.black),
                                                      SizedBox(height: 4),
                                                      Text("Thêm ảnh",
                                                          style: TextStyle(
                                                              fontSize: 12)),
                                                    ],
                                                  )
                                                      : null,
                                                );
                                              },
                                            ),
                                          ),
                                        ),


                                        // Dòng 2: Stock - Price - Discount Price
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                decoration: InputDecoration(
                                                  labelText: 'Số lượng',
                                                  prefixIcon: const Icon(Icons.inventory),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                keyboardType: TextInputType.number,
                                                onChanged: (val) {
                                                  _generatedVariants[index]['Stock'] = int.tryParse(val.trim()) ?? 0;
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: TextField(
                                                decoration: InputDecoration(
                                                  labelText: 'Giá',
                                                  prefixIcon: const Icon(Icons.attach_money),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                keyboardType: TextInputType.number,
                                                onChanged: (val) {
                                                  _generatedVariants[index]['Price'] = double.tryParse(val.trim()) ?? 0.0;
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: TextField(
                                                decoration: InputDecoration(
                                                  labelText: 'Giá ưu đãi',
                                                  prefixIcon: const Icon(Icons.money_off),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                keyboardType: TextInputType.number,
                                                onChanged: (val) {
                                                  _generatedVariants[index]['SalePrice'] = double.tryParse(val.trim()) ?? 0.0;
                                                },
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 12),

                                        // Dòng 3: Description
                                        TextField(
                                          maxLines: 2,
                                          decoration: InputDecoration(
                                            labelText: 'Miêu tả',
                                            prefixIcon: const Icon(
                                                Icons.description),
                                            border: OutlineInputBorder(
                                                borderRadius: BorderRadius
                                                    .circular(8)),
                                          ),
                                          onChanged: (val) =>
                                          _generatedVariants[index]['Description'] =
                                              val.trim(),
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                    ),


                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ],
                ],
              ),
            ),

            const SizedBox(width: 24),

            /// Cột phải
            Expanded(
              flex: 2,
              child: ListView(
                padding: const EdgeInsets.all(0),
                children: [
                  _sectionTitle("Ảnh nền"),
                  const SizedBox(height: 8),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _pickThumbnailImage,
                      child: Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _productData['thumbnailUrl'] != ''
                            ? Image.network(
                            _productData['thumbnailUrl'], fit: BoxFit.cover)
                            : const Center(
                            child: Text("+ Thêm", style: TextStyle(
                                color: Colors.grey))),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  _sectionTitle("Tất cả ảnh"),
                  const SizedBox(height: 8),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _pickMultipleAdditionalImages,
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _productData['additionalImages'].isNotEmpty
                            ? ListView(
                          scrollDirection: Axis.horizontal,
                          children: _productData['additionalImages']
                              .map<Widget>((url) =>
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Image.network(url, width: 100,
                                    height: 100,
                                    fit: BoxFit.cover),
                              ))
                              .toList(),
                        )
                            : const Center(child: Text(
                            "+ Thêm hình ảnh sản phẩm bổ sung", style: TextStyle(
                            color: Colors.grey))),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Obx(() {
                    final brands = brand_controller.allBrands;
                    return _dropdownFieldWithOnChanged(
                      label: "Thương hiệu",
                      items: brands.map((b) => b.name).toList(),
                      onChanged: (String? selectedName) {
                        final selectedBrand = brands.firstWhere((b) => b.name == selectedName);

                        setState(() {
                          _selectedBrandId = selectedBrand.id;
                          _selectedBrandName = selectedBrand.name;
                          _selectedBrandImage = selectedBrand.image;
                          _selectedBrandIsFeatured = selectedBrand.isFeatured;
                          _selectedBrandProductsCount = selectedBrand.productsCount;
                        });
                      },
                    );
                  }),


                  const SizedBox(height: 16),
                  Obx(() {
                    final categories = category_controller.allCategories;

                    return _dropdownFieldWithOnChanged(
                      label: "Danh mục",
                      items: categories.map((c) => c.name).toList(),
                      onChanged: (String? selectedName) {
                        final category = categories.firstWhere((c) =>
                        c.name == selectedName);
                        setState(() {
                          _selectedCategoryId = category.id;
                        });
                      },
                    );
                  }),

                  SizedBox(height: 24,),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.black),
                            ),
                          ),
                          child: const Text("Hủy")
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => createProduct(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.blue),
                          ),
                        ),
                        child: const Text("Lưu"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _dropdownFieldWithOnChanged({
    required String label,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          isExpanded: true,
          value: items.isNotEmpty ? items.first : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white, // ✅ nền trắng cho dropdown
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          items: items.map((value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  _radioOption(String label) {
    return Row(
      children: [
        Radio<String>(
          value: label,
          groupValue: _productType,
          onChanged: (value) {
            setState(() {
              _productType = value!;
              _productTypeNew = value == 'Đơn' ? 'single' : 'variable';
            });
          },
        ),
        Text(label),
      ],
    );
  }

  Widget _sectionTitle(String text) =>
      Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      );

  Widget _inputField(String label,
      {int maxLines = 1, TextEditingController? controller}) {
    return Container(
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.black)
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
      ),
    );
  }

}
