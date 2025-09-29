import 'package:flutter/material.dart';
import 'package:group_buying/service/app/pickup_service.dart';
import 'package:intl/intl.dart'; // 用於格式化時間

class PickupPage extends StatefulWidget {
  static const routeName = '/pickup_page';

  const PickupPage({super.key});

  @override
  State<PickupPage> createState() => _PickupPageState();
}

class _PickupPageState extends State<PickupPage> {
  late String facebookId = '';
  late int customerId = 0;

  List<dynamic> _pickupData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (args == null ||
          !args.containsKey('facebook_id') ||
          !args.containsKey('id')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('缺少必要參數')),
        );
        Navigator.pop(context);
        return;
      }

      setState(() {
        facebookId = args['facebook_id'];
        customerId = args['id'];
      });
      _fetchPickupData();
    });
  }

  Future<void> _fetchPickupData() async {
    setState(() => _isLoading = true);
    try {
      final List<dynamic> result = await PickupService.getData(customerId);

      List<dynamic> updatedData = await Future.wait(result.map((item) async {
        final productDetails =
            await PickupService.getProductTitle(item['product_id']);
        item['title'] = productDetails['title'];
        return item;
      }).toList());

      // 排序邏輯：未取貨的項目（received_time 為 null）排在上方
      updatedData.sort((a, b) {
        if (a['received_time'] == null && b['received_time'] != null) {
          return -1;
        } else if (a['received_time'] != null && b['received_time'] == null) {
          return 1;
        } else {
          return 0;
        }
      });

      if (!mounted) return;
      setState(() {
        _pickupData = updatedData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      // 使用 AlertDialog 顯示錯誤訊息
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('錯誤'),
            content: Text('載入資料失敗: $e'),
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

  Future<void> _confirmPickup(int id) async {
    try {
      final String currentTime =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()); // 格式化當下時間
      await PickupService.putData(id, currentTime); // 使用 API 更新 received_time
      if (!mounted) return;

      setState(() {
        final item = _pickupData.firstWhere((element) => element['id'] == id);
        item['received_time'] = currentTime; // 更新本地資料
      });

      // 顯示成功訊息的對話框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('成功'),
            content: const Text('取貨成功'),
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
      // 顯示失敗訊息的對話框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('錯誤'),
            content: Text('取貨失敗: $e'),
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

  Future<void> _deletePickupItem(int id) async {
    try {
      await PickupService.deleteData(id);
      if (!mounted) return;
      setState(() {
        _pickupData.removeWhere((item) => item['id'] == id);
      });

      // 顯示成功訊息的對話框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('成功'),
            content: const Text('刪除成功'),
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
      // 顯示失敗訊息的對話框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('錯誤'),
            content: Text('刪除失敗: $e'),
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

  void _showDeleteConfirmationDialog(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認刪除'),
        content: const Text('確定要刪除此項目嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deletePickupItem(id);
            },
            child: const Text('確定'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          '臉書帳號:$facebookId id:($customerId)',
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pickupData.isEmpty
              ? const Center(child: Text('查無資料'))
              : ListView.builder(
                  itemCount: _pickupData.length,
                  itemBuilder: (context, index) {
                    final data = _pickupData[index];
                    final bool isPickedUp = data['received_time'] != null;
                    final int totalPrice =
                        data['quantity'] * data['price']; // 提前計算總價

                    return Card(
                      color: Colors.blue[100],
                      elevation: 6,
                      shadowColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: Colors.green, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        title: Row(
                          children: [
                            ElevatedButton(
                              onPressed: isPickedUp
                                  ? null
                                  : () => _confirmPickup(data['id']),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isPickedUp
                                    ? Colors.grey[400]
                                    : Colors.green,
                                minimumSize: const Size(90, 40),
                              ),
                              child: Text(
                                isPickedUp ? '已取貨' : '確認取貨',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),

                            const SizedBox(width: 10), // 添加按鈕和商品名稱的間距
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '商品名稱: ${data['title']}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  '數量: ${data['quantity']}',
                                  style: const TextStyle(
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 10), // 添加商品名稱和數量之間的間距
                                Text(
                                  '單價: ${data['price']} 元',
                                  style: const TextStyle(
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '總價: $totalPrice 元', // 直接使用已計算的總價
                                  style: const TextStyle(
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text('ID: ${data['id']}'),
                                const SizedBox(width: 10),
                                Text('商品ID: ${data['product_id']}'),
                              ],
                            ),
                            Text('訂單創建時間: ${data['order_creation_time']}'),
                            Row(
                              children: [
                                Text('取貨時間: ${data['received_time'] ?? "未取貨"}'),
                              ],
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _showDeleteConfirmationDialog(data['id']),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
