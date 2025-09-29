import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class ProductSearchService {
  int totalCount = 0;

  /// 從遠端 API 獲取商品資料
  Future<List<Map<String, dynamic>>> getdata({String filter = 'all'}) async {
    try {
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      // 構建 API 請求的 URL
      final String url = '$apiPrefix/data/groupbuying/ProductSearch/ALL+TOTAL';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode == 200) {
        // 解析 JSON 資料
        final Map<String, dynamic> responseData =
            jsonDecode(utf8.decode(response.bodyBytes));

        // 更新 totalCount
        totalCount = responseData['total_count'] ?? 0;

        // 確保 items 存在且是列表
        final List<dynamic> items = responseData['items'] ?? [];
        // debugPrint('伺服器返回資料：$items');

        // 轉換每個項目
        return items.map((item) {
          return {
            'id': item['id'],
            'image_url': item['image_url']?.isNotEmpty == true
                ? item['image_url']
                : 'default', // 預設為 'default'，若 image_url 為空則使用
            'title': item['title'],
            'price': item['price'],
            'quantity': item['quantity'],
            'source_purchase': item['source_purchase'], //進貨來源
            'employee_name': item['employee_name'], // 新增進貨人員欄位
            'receipt_time': item['receipt_time'],
          };
        }).toList();
      } else {
        throw Exception('無法獲取資料：${response.statusCode}');
      }
    } catch (e) {
      throw Exception('請求錯誤：$e');
    }
  }

  /// 新增商品資料
  Future<void> postData(Map<String, dynamic> productData) async {
    try {
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      final String apiUrl = '$apiPrefix/data/groupbuying/ProductSearch/Post';
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
        body: jsonEncode(productData),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));
        debugPrint('商品新增成功: $responseData');
      } else {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(
            '商品新增失敗，狀態碼: ${response.statusCode}, 錯誤訊息: $responseData');
      }
    } catch (e) {
      debugPrint('商品新增失敗，錯誤: $e');
      rethrow;
    }
  }

  /// 刪除商品資料
  Future<void> deleteData(String id) async {
    try {
      // 確保 ID 為有效的整數
      if (id.isEmpty || int.tryParse(id) == null) {
        throw Exception('商品 ID 必須是有效的整數');
      }

      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      final String url = '$apiPrefix/data/groupbuying/ProductSearch/$id';
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode != 200) {
        // debugPrint('伺服器回應：${utf8.decode(response.bodyBytes)}');
        throw Exception('商品刪除失敗，狀態碼: ${response.statusCode}');
      }
      debugPrint('商品刪除成功，商品 ID: $id');
    } catch (e) {
      debugPrint('刪除商品時發生錯誤: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getemployeeProducts(
      {String filter = 'store'}) async {
    try {
      // 獲取 Hive 中存儲的 `employee_name`
      final box = Hive.box('userBox');
      final employeeName = box.get('employee_name', defaultValue: '');

      // 檢查是否獲取到有效的 `employee_name`
      if (employeeName.isEmpty) {
        throw Exception('Employee name not found in Hive storage');
      }

      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      // 構建 API 請求的 URL
      final String url =
          '$apiPrefix/data/groupbuying/ProductSearch/search/employee/$employeeName';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode == 200) {
        // 嘗試將頂層 JSON 結構解析為 List
        final List<dynamic> items = jsonDecode(utf8.decode(response.bodyBytes));

        debugPrint('伺服器返回資料：$items');

        // 將列表中的每個項目轉換為 Map<String, dynamic>
        return items.map((item) {
          return {
            'id': item['id'],
            'title': item['title'],
            'price': item['price'],
            'quantity': item['quantity'],
            'source_purchase': item['source_purchase'], //進貨來源
            'employee_name': item['employee_name'], // 新增進貨人員欄位
            'receipt_time': item['receipt_time'],
          };
        }).toList();
      } else {
        throw Exception('無法獲取資料：${response.statusCode}');
      }
    } catch (e) {
      throw Exception('請求錯誤：$e');
    }
  }

  /// 根據商品 ID 獲取商品資訊，檢查是否存在
  Future<List<dynamic>> getProductId(String id) async {
    try {
      final String apiPrefix = ApplicationConfiguration.apiPrefix;
      final String xToken = ApplicationConfiguration.xToken;

      final String url =
          '$apiPrefix/data/groupbuying/OrderManagement/product_id/$id';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      }
    } catch (e) {
      debugPrint('請求錯誤: ${e.toString()}');
    }
    return [];
  }
}
