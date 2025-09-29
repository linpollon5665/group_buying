import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PickupService {
  static Future<List<dynamic>> getData(int customerId) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;

    final xToken = ApplicationConfiguration.xToken;

    final url = Uri.parse(
        '$apiPrefix/data/groupbuying/OrderManagement/customer/$customerId');
    final headers = {
      'x-database-key': ApplicationConfiguration.databaseKey,
      'Content-Type': 'application/json',
      'x-token': xToken,
    };

    try {
      final response = await http.get(url, headers: headers);
      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final List<dynamic> data = json.decode(response.body);
          for (var item in data) {
            if (item is Map && item.containsKey('product_id')) {
              debugPrint('Product ID: ${item['product_id']}');
            } else {
              debugPrint('Invalid item format: $item');
            }
          }
          return data;
        } catch (e) {
          debugPrint('JSON Parsing Error: $e');
          throw Exception('Failed to parse JSON: $e');
        }
      } else {
        debugPrint('Error Response: ${response.body}');
        throw Exception(
            'Failed to fetch customer data with status code ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('HTTP Request Error: $e');
      throw Exception('Failed to fetch customer data: $e');
    }
  }

  static Future<Map<String, dynamic>> getProductTitle(int productId) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;

    final url =
        Uri.parse('$apiPrefix/data/groupbuying/ProductSearch/$productId');
    final headers = {
      'x-database-key': ApplicationConfiguration.databaseKey,
      'Content-Type': 'application/json',
      'x-token': xToken,
    };

    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to fetch product title');
    }
  }

  /// 刪除商品資料
  static Future<void> deleteData(int id) async {
    try {
      // 確保 ID 為有效的整數
      if (id <= 0) {
        throw Exception('商品 ID 必須是正整數');
      }

      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      final String url = '$apiPrefix/data/groupbuying/OrderManagement/$id';
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode != 200) {
        debugPrint('伺服器回應：${utf8.decode(response.bodyBytes)}');
        throw Exception('商品刪除失敗，狀態碼: ${response.statusCode}');
      }

      debugPrint('商品刪除成功，商品 ID: $id');
    } catch (e) {
      debugPrint('刪除商品時發生錯誤: $e');
    }
  }

  /// 更新取貨時間的 API 方法
  static Future<void> putData(int id, String receivedTime) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;
    final databaseKey = ApplicationConfiguration.databaseKey;
    final response = await http.put(
      Uri.parse(
          '$apiPrefix/data/groupbuying/OrderManagement/$id'), // 替換成正確的 API 端點
      headers: {
        'x-database-key': databaseKey,
        'Content-Type': 'application/json',
        'x-token': xToken,
      },
      body: jsonEncode({'received_time': receivedTime}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update pickup data');
    }
  }
}
