import 'package:get/get.dart';

class MenuWebController extends GetxController {
  static MenuWebController get instance => Get.find();

  final RxString selectedMenu = "Tổng quan".obs;

  void selectMenu(String menu) {
    selectedMenu.value = menu;
  }
}
