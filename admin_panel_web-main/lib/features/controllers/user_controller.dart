import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


import '../../utils/popups/loaders.dart';
import '../models/user_model.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  final Rx<UserModel> user = UserModel.empty().obs;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      isLoading.value = true;
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        final doc = await _firestore.collection('Users').doc(currentUser.uid).get();
        if (doc.exists) {
          user.value = UserModel.fromSnapshot(doc);
        } else {
          TLoaders.errorSnackBar(title: 'Lỗi', message: 'Không tìm thấy người dùng trong cơ sở dữ liệu.');
        }
      }
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Lỗi', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void logout() async {
    await _auth.signOut();
    Get.offAllNamed('/login');
  }

  final allUsers = <UserModel>[].obs;
  final filteredUsers = <UserModel>[].obs;
  final selectedUserIds = <String>{}.obs;

  Future<void> fetchAllUsers() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance.collection('Users').get();
      final users = querySnapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();

      // Lọc bỏ user hiện tại dựa trên user.value.id
      final currentUserId = user.value.id;
      final filteredList = users.where((u) => u.id != currentUserId).toList();

      allUsers.assignAll(filteredList);
      filteredUsers.assignAll(filteredList);
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Lỗi', message: e.toString());
    }
  }

  int get totalVisitors {
    return allUsers.length;
  }

  Future<UserModel?> fetchUserById(String userId) async {
    try {
      final doc = await _firestore.collection('Users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Lỗi tải người dùng', message: e.toString());
    }
    return null;
  }


  void filterUsers(String keyword) {
    if (keyword.isEmpty) {
      filteredUsers.assignAll(allUsers);
    } else {
      filteredUsers.value = allUsers.where((user) =>
      user.fullName.toLowerCase().contains(keyword.toLowerCase()) ||
          user.email.toLowerCase().contains(keyword.toLowerCase())
      ).toList();
    }
  }

  void toggleSelect(String userId) {
    if (selectedUserIds.contains(userId)) {
      selectedUserIds.remove(userId);
    } else {
      selectedUserIds.add(userId);
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await FirebaseFirestore.instance.collection('Users').doc(userId).delete();
      allUsers.removeWhere((u) => u.id == userId);
      filteredUsers.removeWhere((u) => u.id == userId);
      selectedUserIds.remove(userId);
      TLoaders.successSnackBar(title: 'Xóa thành công', message: 'Người dùng đã được xóa');
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Lỗi xóa người dùng', message: e.toString());
    }
  }

  final int usersPerPage = 10;
  final currentPage = 1.obs;

  List<UserModel> get paginatedUsers {
    final start = (currentPage.value - 1) * usersPerPage;
    final end = start + usersPerPage;
    return filteredUsers.sublist(
      start,
      end > filteredUsers.length ? filteredUsers.length : end,
    );
  }

  int get totalPages =>
      (filteredUsers.length / usersPerPage).ceil();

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


}