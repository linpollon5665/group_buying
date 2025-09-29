import 'package:flutter/material.dart';
import 'package:group_buying/service/app/product_search_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class AddPersonalProduct extends StatefulWidget {
  static const routeName = '/add_personal_product';

  const AddPersonalProduct({super.key});

  @override
  AddPersonalProductState createState() => AddPersonalProductState();
}

class AddPersonalProductState extends State<AddPersonalProduct> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _imagesUrlController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _sourcePurchaseController =
      TextEditingController();
  String _employeeName = '未知姓名'; // 初始建單人員名稱

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeEmployeeName();
  }

  Future<void> _initializeEmployeeName() async {
    final box = await Hive.openBox('userBox');
    final employeeName = box.get('employee_name', defaultValue: '未知姓名');
    setState(() {
      _employeeName = employeeName; // 更新建單人員名稱
    });
  }

  @override
  void dispose() {
    _imagesUrlController.dispose();
    _titleController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _sourcePurchaseController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      // 格式化時間為 yyyy-MM-dd HH:mm:ss
      final receiptTime =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final productData = {
        'image_url': _imagesUrlController.text,
        'title': _titleController.text,
        'price': _priceController.text,
        'quantity': int.tryParse(_quantityController.text) ?? 0,
        'source_purchase': _sourcePurchaseController.text,
        'employee_name': _employeeName, // 使用不可修改的建單人員名稱
        'receipt_time': receiptTime, // 使用格式化的時間
      };

      try {
        final productService = ProductSearchService();
        await productService.postData(productData);
        if (!mounted) return;

        // 顯示成功的小視窗
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('成功'),
              content: const Text('商品新增成功'),
              actions: [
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

        // 清空輸入框
        _imagesUrlController.clear();
        _titleController.clear();
        _priceController.clear();
        _quantityController.clear();
        _sourcePurchaseController.clear();
      } catch (e) {
        if (!mounted) return;

        // 顯示失敗的小視窗
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('錯誤'),
              content: Text('商品新增失敗: $e'),
              actions: [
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
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // 設置背景顏色為白色
      appBar: AppBar(
        centerTitle: true, // 將 AppBar 標題置中
        backgroundColor: Colors.lightBlueAccent,
        title: const Text(
          '新增個人商品',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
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
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _imagesUrlController,
                      decoration:
                          const InputDecoration(labelText: '商品圖片網址(可填/可不填)'),
                    ),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: '商品名稱'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請輸入商品名稱';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: '價格'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請輸入價格';
                        }
                        if (double.tryParse(value) == null) {
                          return '價格必須是數字';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(labelText: '數量'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請輸入數量';
                        }
                        if (int.tryParse(value) == null) {
                          return '數量必須是整數';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _sourcePurchaseController,
                      decoration: const InputDecoration(labelText: '進貨來源'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請輸入進貨來源';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    // 不可修改的建單人員名稱，靠左顯示
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // 靠左對齊
                      children: [
                        const Text(
                          '建單人員：',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          _employeeName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlueAccent,
                        fixedSize: const Size(100, 50),
                      ),
                      child: const Text('確認新增商品'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
