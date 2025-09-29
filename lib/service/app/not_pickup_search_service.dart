import 'dart:convert';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;

// Customer Model
class Customer {
  final int id;
  final String facebookId;

  Customer({required this.id, required this.facebookId});

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      facebookId: json['facebook_id'],
    );
  }
}

// Product Model
class Product {
  final int id;
  final String title;

  Product({required this.id, required this.title});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
    );
  }
}

class NotPickupSearchService {
  // 提取 headers 為共用函式
  static Map<String, String> _getHeaders() {
    return {
      'x-database-key': ApplicationConfiguration.databaseKey,
      'accept': 'application/json',
      'x-token': ApplicationConfiguration.xToken,
    };
  }

  static Future<List<Map<String, dynamic>>> getPicSea() async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final response = await http.get(
      Uri.parse(
          '$apiPrefix/data/groupbuying/OrderManagement/received_time/?received_time=null'),
      headers: _getHeaders(), // 使用共用 headers
    );

    if (response.statusCode == 200) {
      final List<dynamic> body = json.decode(response.body);
      return body.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load initial data');
    }
  }

  static Future<Customer> getCustomer(int customerId) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final response = await http.get(
      Uri.parse('$apiPrefix/data/groupbuying/CustomerOrder/$customerId'),
      headers: _getHeaders(), // 修正：補上 headers
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body =
          jsonDecode(utf8.decode(response.bodyBytes));
      return Customer.fromJson(body);
    } else {
      throw Exception('Failed to load customer data');
    }
  }

  static Future<Product> getProduct(int productId) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final response = await http.get(
      Uri.parse('$apiPrefix/data/groupbuying/ProductSearch/$productId'),
      headers: _getHeaders(), // 修正：補上 headers
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body =
          jsonDecode(utf8.decode(response.bodyBytes));
      return Product.fromJson(body);
    } else {
      throw Exception('Failed to load product data');
    }
  }
}
