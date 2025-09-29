import 'package:flutter/material.dart';
import 'package:group_buying/service/app/not_pickup_search_service.dart';

// Model to combine all the data
class NotPickupData {
  final int customerId;
  final String facebookId;
  final int productId;
  final String title;

  NotPickupData({
    required this.customerId,
    required this.facebookId,
    required this.productId,
    required this.title,
  });
}

class NotPickupSearch extends StatefulWidget {
  static const routeName = '/not_pickup_search';

  const NotPickupSearch({super.key});

  @override
  NotPickupSearchState createState() => NotPickupSearchState();
}

class NotPickupSearchState extends State<NotPickupSearch> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  List<NotPickupData> _products = [];
  List<NotPickupData> _filteredProducts = [];
  int _totalProducts = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final List<Map<String, dynamic>> initialData =
          await NotPickupSearchService.getPicSea();

      // 透過 Future.wait() 並行請求提升效能
      List<Customer> customers = await Future.wait(initialData.map(
          (item) => NotPickupSearchService.getCustomer(item['customer_id'])));

      List<Product> products = await Future.wait(initialData.map(
          (item) => NotPickupSearchService.getProduct(item['product_id'])));

      List<NotPickupData> combinedData = List.generate(
        initialData.length,
        (i) => NotPickupData(
          customerId: customers[i].id,
          facebookId: customers[i].facebookId,
          productId: products[i].id,
          title: products[i].title,
        ),
      );

      setState(() {
        _products = combinedData;
        _filteredProducts = combinedData;
        _totalProducts = _products.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('數據加載失敗: $e');
    }
  }

  void _filterProducts() {
    final searchTerm = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        return product.facebookId.toLowerCase().contains(searchTerm) ||
            product.title.toLowerCase().contains(searchTerm);
      }).toList();
    });
  }

  void _showError(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.teal,
        title: Text(
          '未取貨查詢：($_totalProducts)',
          style: const TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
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
                      labelText: '搜尋 Facebook 帳號 或 商品名稱',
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
                      ? const Center(child: Text('沒有資料'))
                      : ListView.builder(
                          itemCount: _filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = _filteredProducts[index];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Card(
                                color: Colors.green[100],
                                elevation: 6,
                                shadowColor: Colors.teal,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      color: Colors.teal, width: 2),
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
                                              '客戶id: ${product.customerId}   FaceBook帳號: ${product.facebookId}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.black,
                                              ),
                                            ),
                                            Text(
                                              '商品id: ${product.productId}   商品名稱: ${product.title}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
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
