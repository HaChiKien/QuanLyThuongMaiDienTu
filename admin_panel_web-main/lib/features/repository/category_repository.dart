
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../utils/constants/image_strings.dart';
import '../../utils/exceptions/firebase_exceptions.dart';
import '../../utils/exceptions/platform_exceptions.dart';
import '../../utils/popups/full_screen_loader.dart';
import '../../utils/popups/loaders.dart';
import '../controllers/category_controller.dart';
import '../models/category_model.dart';

class CategoryRepository extends GetxController {
  static CategoryRepository get instance => Get.find();

  /// Biến
  final _db = FirebaseFirestore.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lấy tất cả các danh mục
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final snapshot = await _db.collection('Categories').get();
      final list = snapshot.docs.map((document) => CategoryModel.fromSnapshot(document)).toList();
      return list;
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw TPlatformException(e.code).message;
    } catch (e) {
      throw 'Có gì đó không đúng';
    }
  }




  Future<List<CategoryModel>> getSubCategories(String categoryId) async {
    try {
      print('Truy vấn danh mục con với ParentId: $categoryId');
      final snapshot = await _db.collection('Categories').where('ParentId', isEqualTo: categoryId).get();

      final result = snapshot.docs.map((e) => CategoryModel.fromSnapshot(e)).toList();
      print('Danh mục con tìm thấy: ${result.map((e) => e.name).toList()}');

      return result;
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw TPlatformException(e.code).message;
    } catch (e) {
      throw 'Có gì đó không đúng';
    }
  }


  Future<void> uploadCategoriesToFirestore(List<CategoryModel> categories) async {
    for (var category in categories) {
      try {
        // Tạo một document với ID riêng hoặc sử dụng ID của category
        await _firestore.collection('Categories').doc(category.id).set({
          'Name': category.name,
          'Image': category.image,
          'IsFeatured': category.isFeatured,
          'ParentId': category.parentId,
        });
        print('Đã tải: ${category.name}');
      } catch (e) {
        print('Không tải được ${category.name}: $e');
      }
    }
  }


}
