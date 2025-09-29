import 'package:flutter/material.dart';
import 'package:group_buying/app/add_customer.dart';
import 'package:group_buying/app/add_personal_product.dart';
import 'package:group_buying/app/add_product.dart';
import 'package:group_buying/app/add_staff.dart';
import 'package:group_buying/app/customer_order.dart';
import 'package:group_buying/app/home_page.dart';
import 'package:group_buying/app/not_pickup_search.dart';
import 'package:group_buying/app/order_management.dart';
import 'package:group_buying/app/pickup_page.dart';
import 'package:group_buying/app/settings_page.dart';
import 'package:group_buying/common/login_page.dart';
import 'package:group_buying/common/forget_the_password.dart';

import 'package:group_buying/app/edit_employee_information.dart';
import 'package:group_buying/common/register.dart';
import 'package:group_buying/config/application_configuration.dart';

import 'package:hive_flutter/hive_flutter.dart';
// 用於獲取存儲路徑

import 'package:group_buying/app/product_search.dart';

import 'package:group_buying/app/staff_information.dart';

import 'package:group_buying/common/privacy_policy.dart';

import 'package:group_buying/app/pickup_management.dart';

import 'package:group_buying/common/membership_terms.dart';

import 'package:group_buying/base_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 加載環境配置
  ApplicationConfiguration config = ApplicationConfiguration();
  await config.loadModelFromEnv();

  // 初始化 Hive
  await Hive.initFlutter();

  // 打開一個 box（用於存放登入資料）
  await Hive.openBox('userBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'group_buying App',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      // 設定初始路由
      initialRoute: '/login',
      // 定義路由表
      routes: {
        //登入頁面相關
        '/login': (context) => const LoginPage(), // 登入頁
        '/forget_the_password': (context) => const ForgetThePassword(), // 忘記密碼
        '/register': (context) => const Register(), // 註冊頁
        '/membership_terms': (context) => const MembershipTerms(), // 詳讀註冊條款
        '/privacy_policy': (context) => const PrivacyPolicy(), // 隱私權條款
        //首頁相關
        '/home': (context) => const BasePage(child: HomePage()), // 首頁
        '/settings_page': (context) =>
            const BasePage(child: SettingsPage()), // 首頁設定
        '/edit_employee_information': (context) =>
            const BasePage(child: EditEmployeeInformation()), // 編輯登入員工資料
        '/add_personal_product': (context) =>
            const BasePage(child: AddPersonalProduct()), // 新增個人商品資料

        '/product_search': (context) =>
            const BasePage(child: ProductSearch()), // 商品管理
        '/add_product': (context) =>
            const BasePage(child: AddProduct()), //新增員工資料

        '/pickup_management': (context) =>
            const BasePage(child: PickupManagement()), // 取貨管理
        '/pickup_page': (context) =>
            const BasePage(child: PickupPage()), // 確認取貨
        '/not_pickup_search': (context) =>
            const BasePage(child: NotPickupSearch()), // 未取貨查詢

        '/customer_order': (context) =>
            const BasePage(child: CustomerOrder()), //客戶管理
        '/add_customer': (context) =>
            const BasePage(child: AddCustomer()), //新增客戶
        '/add_staff': (context) => const BasePage(child: AddStaff()), //新增員工資料

        '/order_management': (context) =>
            const BasePage(child: OrderManagement()), // 訂單管理

        //外帶連結

        '/staff_information': (context) =>
            const BasePage(child: StaffInformation()), // 員工資料

        // 可以繼續添加更多頁面路由
      },
    );
  }
}
