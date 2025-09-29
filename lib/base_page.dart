import 'package:flutter/material.dart';

class BasePage extends StatelessWidget {
  final Widget child;

  const BasePage({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.green[400],
        selectedFontSize: 16,
        unselectedFontSize: 14,
        iconSize: 30,
        currentIndex: _getSelectedIndex(context),
        onTap: (index) => _onTabTapped(context, index),
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'lib/assets/images/icon/product.png',
              width: 50,
              height: 40,
            ),
            label: '商品管理',
          ),
          BottomNavigationBarItem(
              icon: Image.asset(
                'lib/assets/images/icon/pickup.png',
                width: 50,
                height: 40,
              ),
              label: '取貨管理'),
          BottomNavigationBarItem(
              icon: Image.asset(
                'lib/assets/images/icon/home.png',
                width: 50,
                height: 40,
              ),
              label: '首頁'),
          BottomNavigationBarItem(
              icon: Image.asset(
                'lib/assets/images/icon/people.png',
                width: 50,
                height: 40,
              ),
              label: '客戶管理'),
          BottomNavigationBarItem(
              icon: Image.asset(
                'lib/assets/images/icon/person.png',
                width: 50,
                height: 40,
              ),
              label: '員工資料'),
        ],
      ),
    );
  }

  int _getSelectedIndex(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    switch (currentRoute) {
      case '/product_search':
        return 0;
      case '/pickup_management':
        return 1;
      case '/home':
        return 2;
      case '/customer_order':
        return 3;
      case '/staff_information':
        return 4;
      default:
        return 2; // 預設首頁
    }
  }

  void _onTabTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/product_search');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/pickup_management');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/customer_order');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/staff_information');
        break;
    }
  }
}
