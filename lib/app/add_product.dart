import 'package:flutter/material.dart';
import 'package:group_buying/service/app/product_search_service.dart';
import 'package:intl/intl.dart';

class AddProduct extends StatefulWidget {
  static const routeName = '/add_product';

  const AddProduct({super.key});

  @override
  AddProductState createState() => AddProductState();
}

class AddProductState extends State<AddProduct> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _imagesUrlController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _sourcePurchaseController =
      TextEditingController();
  final TextEditingController _employeeNameController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _imagesUrlController.dispose();
    _titleController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _sourcePurchaseController.dispose();
    _employeeNameController.dispose();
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
        'employee_name': _employeeNameController.text,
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
        _employeeNameController.clear();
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
      backgroundColor: Colors.white, // 設置背景顏色為
      appBar: AppBar(
        centerTitle: true, // 將 AppBar 標題置中
        backgroundColor: Colors.purpleAccent,
        title: const Text(
          '新增商品',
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
                    TextFormField(
                      controller: _employeeNameController,
                      decoration: const InputDecoration(labelText: '建單人員'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請輸入建單人員名稱';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        fixedSize: const Size(80, 50),
                      ),
                      child: const Text(
                        '確認新增商品',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
