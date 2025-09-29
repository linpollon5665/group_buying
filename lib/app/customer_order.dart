import 'package:flutter/material.dart';
import 'package:group_buying/service/app/customer_order_service.dart';

class CustomerOrder extends StatefulWidget {
  static const routeName = '/customerOrder';

  const CustomerOrder({super.key});

  @override
  CustomerOrderState createState() => CustomerOrderState();
}

class CustomerOrderState extends State<CustomerOrder> {
  List<dynamic> _customers = [];
  int _totalCustomers = 0;
  List<dynamic> _filteredCustomers = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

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
      final result = await CustomerOrderService.getCustomer();
      if (!mounted) return;
      setState(() {
        _customers = result['customers'];
        _totalCustomers = result['total'];
        _filteredCustomers = result['customers'];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar('讀取客戶資料失敗: $e'); // 錯誤提示封裝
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

  void _deleteCustomer(int index) async {
    final int customerId = _filteredCustomers[index]['id'];

    try {
      final hasOrders =
          await CustomerOrderService.hasCustomerOrders(customerId);
      if (hasOrders) {
        await _showInfoDialog('無法刪除', '帳號有訂貨資料，需先刪除訂貨資料');
        return;
      }
    } catch (e) {
      await _showInfoDialog('錯誤', '檢查訂單資料失敗: $e');
      return;
    }

    final confirmed = await _showConfirmDialog('確認刪除', '確定要刪除此客戶嗎？');
    if (confirmed != true) return;

    try {
      await CustomerOrderService.deleteCustomer(customerId);
      if (!mounted) return;
      setState(() => _isLoading = true);
      _fetchCustomers(); // 重新讀取資料
      await _showInfoDialog('成功', '客戶已刪除');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      await _showInfoDialog('錯誤', '刪除客戶失敗: $e');
    }
  }

  // 以下封裝通用的 UI 方法，避免 async context 問題 ----------------------

  Future<void> _showInfoDialog(String title, String message) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('確定'),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> _showConfirmDialog(String title, String message) async {
    if (!mounted) return null;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('確認'),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.orangeAccent,
        title: Text(
          '客戶管理($_totalCustomers)',
          style: const TextStyle(fontSize: 24, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () async {
              final result =
                  await Navigator.pushNamed(context, '/add_customer');
              if (result == true) {
                _fetchCustomers();
              }
            },
          ),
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
                      labelText: '搜尋 Facebook ID',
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
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Card(
                                elevation: 6,
                                shadowColor: Colors.orangeAccent,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      color: Colors.orangeAccent, width: 2),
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
                                              'FaceBook帳號: ${customer['facebook_id']}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                                '客戶姓名: ${customer['customer_name']}  id：${customer['id']}'),
                                            Text(
                                                'Line ID: ${customer['line_id']}'),
                                            Text('團購群組: ${customer['group']}'),
                                            Text(
                                                '客戶資料建立時間: ${customer['created_date']}'),
                                            Text(
                                                '取貨時間: ${customer['pickup_date']}'),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () => _deleteCustomer(index),
                                      ),
                                    ],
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
