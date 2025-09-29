import 'package:flutter/material.dart';
import 'package:group_buying/service/app/product_search_service.dart';

class ProductSearch extends StatefulWidget {
  static const routeName = '/product_search';

  const ProductSearch({super.key});

  @override
  ProductSearchState createState() => ProductSearchState();
}

class ProductSearchState extends State<ProductSearch> {
  List<Map<String, dynamic>> _products = [];
  int _totalProducts = 0;
  List<Map<String, dynamic>> _filteredProducts = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterProducts); // 確保移除監聽器
    _searchController.dispose();
    super.dispose();
  }

  void _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final productService = ProductSearchService();
      final products = await productService.getdata();
      if (!mounted) return; // 確保 BuildContext 仍然有效
      setState(() {
        _products = products;
        _totalProducts = productService.totalCount;
        _filteredProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return; // 確保 BuildContext 仍然有效
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load products: $e')),
      );
    }
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        final title = product['title']?.toLowerCase() ?? '';
        return title.contains(query);
      }).toList();
    });
  }

  void _deleteProduct(int index) async {
    final String productId = _filteredProducts[index]['id'].toString();

    try {
      final productService = ProductSearchService();
      final List<dynamic> productData =
          await productService.getProductId(productId);

      if (productData.isEmpty) {
        debugPrint('查無商品 ID，商品不存在');

        // 顯示確認刪除視窗
        final confirmed = await _showConfirmDialog('確認刪除', '是否仍要刪除？');

        if (confirmed == true) {
          await productService.deleteData(productId);
          if (mounted) {
            setState(() => _isLoading = true);
            _fetchProducts();
            _showMessageDialog('操作結果', '商品已刪除');
          }
        }
        return;
      }

      // 取得所有 product_id
      final List<String> productIds =
          productData.map((e) => e['product_id'].toString()).toList();
      debugPrint('product_id 列表: $productIds');

      // 檢查是否所有 product_id 都一致
      if (productIds.every((id) => id == productId)) {
        _showMessageDialog('無法刪除', '取貨單資料未刪除，無法刪除此商品');
        return;
      }

      // 確認刪除
      if (!mounted) return;
      final confirmed = await _showConfirmDialog('確認刪除', '確定要刪除此商品嗎？');

      if (confirmed == true) {
        await productService.deleteData(productId);

        if (mounted) {
          setState(() => _isLoading = true);
          _fetchProducts(); // 確保商品列表更新
          _showMessageDialog('操作結果', '商品已刪除');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessageDialog('錯誤', '刪除商品失敗: $e');
      }
    }
  }

// 顯示錯誤或成功訊息對話框
  Future<void> _showMessageDialog(String title, String message) async {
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
              child: const Text('確認'),
            ),
          ],
        );
      },
    );
  }

// 顯示確認對話框
  Future<bool?> _showConfirmDialog(String title, String message) async {
    if (!mounted) return false;
    return await showDialog<bool>(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false, // 拿掉返回上頁的按鈕
        centerTitle: true,
        backgroundColor: Colors.purpleAccent,
        title: Text(
          '商品庫存：($_totalProducts)',
          style: const TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add,
              color: Colors.white,
            ),
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/add_product');
              if (result == true) {
                _fetchProducts(); // 如果返回值為 true，刷新列表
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
                      labelText: '搜尋 商品名稱',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _filterProducts();
                    },
                  ),
                ),
                Expanded(
                  child: _filteredProducts.isEmpty
                      ? const Center(child: Text('沒有商品資料'))
                      : ListView.builder(
                          itemCount: _filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = _filteredProducts[index];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Card(
                                elevation: 6, // 設定陰影的高度
                                shadowColor: Colors.purpleAccent, // 設定陰影的顏色
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      color: Colors.purpleAccent,
                                      width: 2), // 設定邊框顏色與寬度
                                  borderRadius:
                                      BorderRadius.circular(8), // 設定邊框圓角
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
                                              'id: ${product['id']} 商品名稱: ${product['title']}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                                '價格: ${product['price']} 元  數量: ${product['quantity']}'),
                                            Text(
                                                '建單人員: ${product['employee_name']}  進貨來源: ${product['source_purchase']}'),
                                            Text(
                                                '建單時間: ${product['receipt_time']}'),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () => _deleteProduct(index),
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
