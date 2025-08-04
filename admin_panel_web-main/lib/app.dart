import 'package:ecommerce_admin_panel/features/controllers/order_controller.dart';
import 'package:ecommerce_admin_panel/features/screens/admin_panel/admin_screen.dart';
import 'package:ecommerce_admin_panel/features/screens/dashboard/dashboard.dart';
import 'package:ecommerce_admin_panel/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'features/repository/order_repository.dart';
import 'features/screens/login/admin_dashboard.dart';
import 'features/screens/login/login_screen.dart';
import 'utils/constants/colors.dart';
import 'utils/constants/text_strings.dart';
import 'utils/device/web_material_scroll.dart';
import 'utils/theme/theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(OrderRepository());
    return GetMaterialApp(
      initialRoute: '/login',
        getPages: [
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/adminScreen', page: () => const AdminPanel()),
      ],
    );
  }
}

