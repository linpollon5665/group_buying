import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:group_buying/service/app/home_page_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _databaseKey = '載入中...';
  final applicationConfig = ApplicationConfiguration();

  // 從 Hive 獲取用戶資料
  Future<Map<String, dynamic>> _getUserData() async {
    var box = await Hive.openBox('userBox');
    return {
      'employee_name': box.get('employee_name', defaultValue: '未知姓名'),
      'department_name': box.get('department_name', defaultValue: '未知部門'),
    };
  }

  // 從 API 獲取團購資料
  Future<List<Map<String, dynamic>>> _getCaseData() async {
    return await HomepageService().getdata();
  }

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      await applicationConfig.loadModelFromEnv();
      setState(() {
        _databaseKey = ApplicationConfiguration.databaseKey.isNotEmpty
            ? ApplicationConfiguration.databaseKey
            : '未知';
      });
    } catch (e) {
      setState(() {
        _databaseKey = '讀取失敗';
      });
    }
  }

  // 刪除團購項目
  // Future<void> _deleteCaseItem(String id) async {
  //   try {
  //     await HomepageService().deleteData(id);
  //     if (!mounted) return; // 確保 BuildContext 仍然有效

  //     setState(() {
  //       // 刪除後重新載入資料
  //     });

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('刪除成功')),
  //     );
  //   } catch (error) {
  //     if (!mounted) return; // 確保 BuildContext 仍然有效

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('刪除失敗，請稍後再試')),
  //     );
  //   }
  // }

  // 顯示刪除確認提示
  // void _showDeleteConfirmation(String id) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('確認刪除'),
  //       content: const Text('您確定要刪除此項目嗎？'),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //           },
  //           child: const Text('取消'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             _deleteCaseItem(id);
  //           },
  //           child: const Text('確認'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20), // 調整左側間距
          child: Text(
            _databaseKey, // 顯示 databaseKey
            style: const TextStyle(
              fontSize: 16,
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: const Text(
          '個人首頁',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
        actions: [
          TextButton(
            onPressed: () {
              // 登出功能
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('確認登出'),
                  content: const Text('您確定要登出嗎？'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('取消'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushReplacementNamed('/login');
                      },
                      child: const Text('確認'),
                    ),
                  ],
                ),
              );
            },
            child: const Text(
              '登出',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([_getUserData(), _getCaseData()]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('加載資料時出錯'));
          }

          var userData = snapshot.data?[0] ?? {};
          var caseData = snapshot.data?[1] ?? [];

          String name = userData['employee_name'];
          String jobTitle = userData['department_name'];

          var filteredCaseData = caseData
              .where((caseItem) => caseItem['title']
                  .toString()
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
              .toList();

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.lightBlueAccent,
                  Colors.white,
                ],
                stops: [0.0, 0.33],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.lightBlueAccent,
                        // child: Icon(Icons.person,
                        //     size: 50, color: Color.fromARGB(255, 0, 0, 0)),
                        backgroundImage:
                            AssetImage('lib/assets/images/logo/963.png'),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 0, 0, 0),
                                fontSize: 24,
                              )),
                          Text(jobTitle,
                              style: const TextStyle(
                                  fontSize: 16,
                                  color: Color.fromARGB(255, 0, 0, 0))),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios,
                            color: Colors.black),
                        onPressed: () {
                          Navigator.pushNamed(
                              context, '/edit_employee_information');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('我的團購商品(${caseData.length})',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          )),
                      Row(
                        children: [
                          IconButton(
                            icon:
                                const Icon(Icons.settings, color: Colors.black),
                            onPressed: () {
                              Navigator.pushNamed(
                                  context, '/settings_page'); // 設定按鈕
                            },
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                  context, '/add_personal_product');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 162, 198, 252),
                              shadowColor: Colors.black,
                              elevation: 5,
                              side: const BorderSide(
                                  color: Colors.black, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              '團購商品 +',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: '搜尋團購商品...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredCaseData.length,
                      itemBuilder: (context, index) {
                        var caseItem = filteredCaseData[index];
                        return CaseItem(
                          key: Key(caseItem['id'].toString()),
                          id: caseItem['id'].toString(),
                          title: caseItem['title'] ?? '未知名稱',
                          price: caseItem['price']?.toString() ?? '未知價格',
                          quantity: caseItem['quantity']?.toString() ?? '未知數量',
                          sourcePurchase: caseItem['source_purchase'] ?? '未知來源',
                          receiptTime: caseItem['receipt_time'] ?? '未知時間',
                          // onDelete: () {
                          //   _showDeleteConfirmation(caseItem['id'].toString());
                          // },
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/order_management',
                              arguments: {
                                'id': caseItem['id'],
                                'title': caseItem['title'],
                                'price': caseItem['price'] // 傳遞價格參數
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CaseItem extends StatelessWidget {
  final String id;
  final String title;
  final String price;
  final String quantity;
  final String sourcePurchase;
  final String receiptTime;
  // final VoidCallback onDelete;
  final VoidCallback onTap; // 新增

  const CaseItem({
    super.key,
    required this.id,
    required this.title,
    required this.price,
    required this.quantity,
    required this.sourcePurchase,
    required this.receiptTime,
    // required this.onDelete,
    required this.onTap, // 新增
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // 點擊觸發跳轉
      child: Card(
        color: Colors.blue[100],
        margin: const EdgeInsets.only(bottom: 16.0),
        elevation: 6,
        shadowColor: Colors.blueAccent,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.blueAccent, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('商品名稱: $title',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      )),
                  // IconButton(
                  //   icon: const Icon(Icons.delete, color: Colors.red),
                  //   onPressed: onDelete,
                  // ),
                  // const SizedBox(width: 100),
                  Text('ID : $id', style: const TextStyle(fontSize: 16)),
                ],
              ),
              // const SizedBox(height: 4),
              // Text('ID : $id', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('商品單價: $price 元', style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 30),
                  Text('數量: $quantity', style: const TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 4),
              Text('進貨來源: $sourcePurchase',
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text('建立商品時間: $receiptTime',
                  style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
