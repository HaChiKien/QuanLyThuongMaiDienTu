import 'package:get/get.dart';

import '../features/screens/login/login_screen.dart';
import 'routes.dart';

class AppRoute{
  static final List<GetPage> pages = [
    GetPage(name: Routes.login, page: () => LoginScreen()),
  ];
}