import 'dart:async';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class TimeController extends GetxController {
  final RxString currentDateTime = ''.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      updateTime();
    });
  }

  void updateTime() {
    final now = DateTime.now();
    currentDateTime.value = DateFormat('HH:mm:ss - dd/MM/yyyy').format(now);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
