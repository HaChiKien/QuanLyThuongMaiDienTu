import 'package:ecommerce_admin_panel/features/controllers/brand_controller.dart';
import 'package:ecommerce_admin_panel/features/controllers/category_controller.dart';
import 'package:ecommerce_admin_panel/features/controllers/order_controller.dart';
import 'package:ecommerce_admin_panel/features/controllers/product_controller.dart';
import 'package:ecommerce_admin_panel/features/repository/order_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:url_strategy/url_strategy.dart';
import 'app.dart';
import 'features/controllers/menu_controller.dart';
import 'features/controllers/user_controller.dart';
import 'features/repository/user_repository.dart';
import 'firebase_options.dart';

/// Entry point of Flutter App
Future<void> main() async {
  // Ensure that widgets are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetX Local Storage

  // Remove # sign from url
  setPathUrlStrategy();

  // Initialize Firebase & Authentication Repository
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // .then((_) => Get.put(AuthenticationRepository()));

  Get.put(MenuWebController(), permanent: true);

  // Main App Starts here...
  Get.put(UserController());
  Get.put(UserRepository());
  Get.put(ProductController());
  Get.put(MenuController());
  Get.put(OrderRepository());
  Get.put(OrderController());
  Get.put(BrandController());
  Get.put(CategoryController());
  runApp(const App());
}