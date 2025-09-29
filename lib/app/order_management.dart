import 'package:flutter/material.dart';
import 'package:group_buying/service/app/order_management_service.dart';
import 'package:intl/intl.dart';

class OrderManagement extends StatefulWidget {
  const OrderManagement({super.key});

  @override
  OrderManagementState createState() => OrderManagementState();
}

class OrderManagementState extends State<OrderManagement> {
  late Future<List<Map<String, dynamic>>> _customerDataFuture;
  final Map<String, int> _quantities = {}; // 儲存每個客戶的數量，預設為空
  final Set<String> _confirmedOrders = {}; // 儲存已確認的客戶ID

  @override
  void initState() {
    super.initState();
    final service = OrderManagementService(); // 創建服務實例
    _customerDataFuture = service.getCustomer(); // 調用服務的 getCustomer 方法
  }

  void _increaseQuantity(String customerId) {
    setState(() {
      _quantities[customerId] = (_quantities[customerId] ?? 0) + 1;
    });
  }

  void _decreaseQuantity(String customerId) {
    setState(() {
      if ((_quantities[customerId] ?? 0) > 0) {
        _quantities[customerId] = (_quantities[customerId]! - 1);
      }
    });
  }

  Future<void> _confirmOrder(
      String productId, String customerId, String price) async {
    final quantity = _quantities[customerId] ?? 0;
    if (quantity == 0) return; // 如果數量為 0，不執行確認操作

    final orderCreationTime =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final service = OrderManagementService();

    try {
      await service.postData({
        'product_id': productId,
        'customer_id': customerId,
        'quantity': quantity,
        'price': price,
        'order_creation_time': orderCreationTime,
      });

      if (!mounted) return; // 確保當前 Widget 未被卸載
      setState(() {
        _confirmedOrders.add(customerId); // 標記該客戶已確認
      });

      // 顯示成功訊息的對話框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('成功'),
            content: const Text('訂單已成功確認'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 關閉對話框
                },
                child: const Text('確定'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return; // 確保當前 Widget 未被卸載

      // 顯示失敗訊息的對話框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('錯誤'),
            content: Text('訂單確認失敗：$e'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 關閉對話框
                },
                child: const Text('確定'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final String title = args['title']?.toString() ?? '未知名稱';
    final String productId = args['id']?.toString() ?? '未知ID';
    final String price = args['price']?.toString() ?? '0'; // 正確接收價格

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          '商品名稱：$title  (id：$productId)',
          style: const TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.lightBlueAccent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _customerDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('發生錯誤：${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('無資料顯示'),
            );
          }

          final customers = snapshot.data!;
          customers.sort((a, b) {
            final isConfirmedA = _confirmedOrders.contains(a['id']);
            final isConfirmedB = _confirmedOrders.contains(b['id']);
            if (isConfirmedB && !isConfirmedA) return 1; // B 已確認但 A 未確認，B 排在前面
            if (!isConfirmedB && isConfirmedA) return -1; // A 已確認但 B 未確認，A 排在前面
            return 0; // 相同，不改變順序
          });

          return ListView.builder(
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];
              final customerId = customer['id']?.toString() ?? '未知ID';
              final facebookId =
                  customer['facebook_id']?.toString() ?? '未知Facebook ID';
              final quantity = _quantities[customerId] ?? 0; // 預設數量為 0
              final isConfirmed = _confirmedOrders.contains(customerId);

              return Card(
                color: isConfirmed ? Colors.blue : Colors.white,
                elevation: 6,
                shadowColor: Colors.greenAccent,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.greenAccent, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Facebook 帳號: $facebookId'),
                      Text('ID: $customerId'),
                    ],
                  ),
                  subtitle: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text('數量：'),
                          IconButton(
                            icon: const Icon(
                              Icons.remove,
                              color: Colors.red,
                              size: 15.0,
                            ),
                            onPressed: () => _decreaseQuantity(customerId),
                          ),
                          Text(
                            '$quantity',
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                            ),
                          ), // 顯示數量
                          IconButton(
                            icon: const Icon(
                              Icons.add,
                              color: Colors.blue,
                              size: 15.0,
                            ),
                            onPressed: () => _increaseQuantity(customerId),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          // 按鈕的背景顏色設定為白色。
                          backgroundColor:
                              const Color.fromARGB(255, 226, 135, 147),

                          // 按鈕邊框的樣式。
                          side: const BorderSide(
                            color: Colors.grey, // 邊框的顏色設定為灰色。
                          ),

                          // 定義按鈕的形狀。
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15), // 圓角的半徑為 20。
                          ),
                        ),
                        onPressed: isConfirmed
                            ? null
                            : () => _confirmOrder(productId, customerId, price),
                        child: const Text(
                          '確認訂單',
                          style: TextStyle(
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
