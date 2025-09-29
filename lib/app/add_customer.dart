import 'package:flutter/material.dart';
import 'package:group_buying/service/app/customer_order_service.dart';
import 'package:intl/intl.dart'; // 用於格式化日期

class AddCustomer extends StatefulWidget {
  static const routeName = '/add_customer';

  const AddCustomer({super.key});

  @override
  AddCustomerState createState() => AddCustomerState();
}

class AddCustomerState extends State<AddCustomer> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _facebookIdController = TextEditingController();
  final _lineIdController = TextEditingController();
  final _groupController = TextEditingController();
  final _createdDateController = TextEditingController();
  final _pickupDateController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 初始化客戶建立時間為當前時間
    final now = DateTime.now();
    _createdDateController.text = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _facebookIdController.dispose();
    _lineIdController.dispose();
    _groupController.dispose();
    _createdDateController.dispose();
    _pickupDateController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String? formattedPickupDate;
    if (_pickupDateController.text.isNotEmpty) {
      try {
        formattedPickupDate = DateFormat('yyyy-MM-dd HH:mm:ss')
            .format(DateTime.parse(_pickupDateController.text));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('取貨時間格式無效')),
          );
        }
        setState(() => _isLoading = false);
        return;
      }
    }

    final customerData = {
      'customer_name': _customerNameController.text,
      'facebook_id': _facebookIdController.text,
      'line_id': _lineIdController.text,
      'group': _groupController.text,
      'created_date': _createdDateController.text,
      'pickup_date': formattedPickupDate, // 如果為空，會自動傳遞 null
    };

    try {
      await CustomerOrderService.addData(customerData);

      // 確保 context 仍然有效
      if (mounted) {
        Navigator.of(context).pop(true); // 傳遞 true 表示操作成功
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('客戶新增成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('新增客戶失敗: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // 設置背景顏色為
      appBar: AppBar(
        centerTitle: true, // 將 AppBar 標題置中
        backgroundColor: Colors.lightBlueAccent,
        title: const Text(
          '新增客戶',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _customerNameController,
                        decoration: const InputDecoration(labelText: '客戶姓名'),
                      ),
                      TextFormField(
                        controller: _facebookIdController,
                        decoration:
                            const InputDecoration(labelText: 'Facebook ID *'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '請輸入Facebook ID';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _lineIdController,
                        decoration: const InputDecoration(labelText: 'Line ID'),
                      ),
                      TextFormField(
                        controller: _groupController,
                        decoration: const InputDecoration(labelText: '團購群組 *'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '請輸入團購群組';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _createdDateController,
                        decoration: const InputDecoration(labelText: '客戶建立時間'),
                        readOnly: true, // 設置為只讀
                      ),
                      TextFormField(
                        controller: _pickupDateController,
                        decoration: const InputDecoration(labelText: '取貨時間'),
                      ),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                        ),
                        child: const Text(
                          '確認',
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
