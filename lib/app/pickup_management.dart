import 'package:flutter/material.dart';
import 'package:group_buying/service/app/pickup_management_service.dart';
import 'package:intl/intl.dart';

class PickupManagement extends StatefulWidget {
  static const routeName = '/pickup_management';

  const PickupManagement({super.key});

  @override
  PickupManagementState createState() => PickupManagementState();
}

class PickupManagementState extends State<PickupManagement> {
  List<dynamic> _customers = [];
  List<dynamic> _filteredCustomers = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  // bool _isDeleting = false;
  int totalCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
    _searchController.addListener(_filterCustomers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchCustomers() async {
    setState(() => _isLoading = true);
    try {
      final result = await PickupManagementService.getCustomer();
      if (!mounted) return;
      setState(() {
        _customers = result['customers']; // 修改為 'items'
        _filteredCustomers = result['customers']; // 修改為 'items'
        totalCount = result['total_count'] ?? 0; // 確保總數正確
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load customers: $e')),
      );
    }
  }

  void _filterCustomers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCustomers = _customers.where((customer) {
        final facebookId = customer['facebook_id']?.toLowerCase() ?? '';
        return facebookId.contains(query);
      }).toList();
    });
  }

  // void _deleteCustomer(int index) async {
  //   if (_isDeleting) return;
  //   _isDeleting = true;

  //   final int customerId = _filteredCustomers[index]['id'];
  //   final confirmed = await showDialog<bool>(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title:
  //             const Text('確認刪除', style: TextStyle(fontWeight: FontWeight.bold)),
  //         content: const Text('確定要刪除此客戶嗎？'),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop(false);
  //             },
  //             child: const Text('取消'),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop(true);
  //             },
  //             child: const Text('確認'),
  //           ),
  //         ],
  //       );
  //     },
  //   );

  //   if (confirmed == true) {
  //     try {
  //       await PickupManagementService.deleteCustomer(customerId);
  //       if (!mounted) return;
  //       setState(() {
  //         _customers.removeWhere((customer) => customer['id'] == customerId);
  //         _filteredCustomers.removeAt(index);
  //         totalCount--; // 更新總數
  //       });
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('客戶已刪除')),
  //       );
  //     } catch (e) {
  //       if (!mounted) return;
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('刪除失敗: $e')),
  //       );
  //     } finally {
  //       _isDeleting = false;
  //     }
  //   } else {
  //     _isDeleting = false;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.teal,
        title: Text(
          '取貨管理 ($totalCount)',
          style: const TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              // 這裡是按鈕點擊事件邏輯，替換成實際的未取貨查詢功能
              Navigator.pushNamed(context, '/not_pickup_search');
            },
            style: ElevatedButton.styleFrom(
              // 按鈕的背景顏色設定為白色。
              backgroundColor: Colors.white,

              // 按鈕邊框的樣式。
              side: const BorderSide(
                color: Colors.grey, // 邊框的顏色設定為灰色。
              ),

              // 定義按鈕的形狀。
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15), // 圓角的半徑為 20。
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: const Text(
              '未取貨查詢',
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue, // 按鈕文字顏色
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: '搜尋 Facebook 帳號',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredCustomers.isEmpty
                      ? const Center(child: Text('沒有客戶資料'))
                      : ListView.builder(
                          itemCount: _filteredCustomers.length,
                          itemBuilder: (context, index) {
                            final customer = _filteredCustomers[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/pickup_page',
                                  arguments: {
                                    'facebook_id': customer['facebook_id'],
                                    'id': customer['id'],
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Card(
                                  elevation: 6,
                                  shadowColor: Colors.greenAccent,
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                        color: Colors.greenAccent, width: 2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'id: ${customer['id']}   FaceBook帳號: ${customer['facebook_id']}',
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  color: Colors.blue,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                  '團購群組: ${customer['group']}'),
                                              Text(
                                                '客戶資料建立時間: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(customer['created_date']))}',
                                              ),
                                              Text('id: ${customer['id']}'),
                                            ],
                                          ),
                                        ),
                                        // IconButton(
                                        //   icon: const Icon(Icons.delete,
                                        //       color: Colors.red),
                                        //   onPressed: () =>
                                        //       _deleteCustomer(index),
                                        // ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
