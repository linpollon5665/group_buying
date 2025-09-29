import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;

class CustomerOrderService {
  /// 獲取客戶數據的靜態方法
  static Future<Map<String, dynamic>> getCustomer() async {
    try {
      // 使用動態的 ApiPrefix
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;
      // 發送 GET 請求到 API

      final response = await http.get(
        Uri.parse('$apiPrefix/data/groupbuying/CustomerOrder/ALL+TOTAL'),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      // 檢查回應狀態碼
      if (response.statusCode == 200) {
        // 解析 JSON 資料
        final decodedBody = utf8.decode(response.bodyBytes);
        debugPrint('伺服器返回資料：$decodedBody');
        var data = json.decode(decodedBody);
        return {
          'total': data['total_count'], // 總數
          'customers': data['items'], // 客戶列表
        };
      } else {
        throw Exception(
            'Failed to load customers. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // 捕獲任何錯誤並拋出異常
      throw Exception('Failed to fetch customers: $e');
    }
  }

  /// 刪除客戶的靜態方法
  /// http://192.168.2.40:8000/data/groupbuying/CustomerOrder/1?token=miidai
  ///
  static Future<void> deleteCustomer(int customerId) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;
    final deleteUrl =
        '$apiPrefix/data/groupbuying/CustomerOrder/$customerId'; // 假設 API 的刪除 URL 格式
    try {
      // 發送 DELETE 請求到 API
      final response = await http.delete(
        Uri.parse(deleteUrl),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
      );

      // 檢查回應狀態碼
      if (response.statusCode == 200) {
        debugPrint('客戶已成功刪除');
      } else {
        throw Exception(
            '刪除失敗，狀態碼: ${response.statusCode}，訊息: ${response.body}');
      }
    } catch (e) {
      throw Exception('刪除過程中發生錯誤: $e');
    }
  }

  static Future<void> addData(Map<String, dynamic> customerData) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;
    final response = await http.post(
      Uri.parse('$apiPrefix/data/groupbuying/CustomerOrder/Post'),
      headers: {
        'x-database-key': ApplicationConfiguration.databaseKey,
        'Content-Type': 'application/json',
        'x-token': xToken,
      },
      body: json.encode(customerData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
          'Failed to add customer. Status code: ${response.statusCode}, Response: ${response.body}');
    }
  }

  // 檢查該客戶是否有訂單資料
  static Future<bool> hasCustomerOrders(int customerId) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;

    final response = await http.get(
      Uri.parse(
          '$apiPrefix/data/groupbuying/OrderManagement/customer/$customerId'),
      headers: {
        'x-database-key': ApplicationConfiguration.databaseKey,
        'Content-Type': 'application/json',
        'x-token': xToken,
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decodedBody = utf8.decode(response.bodyBytes); // ← 防止中文亂碼
      debugPrint('查詢客戶訂單回傳：$decodedBody');
      final data = jsonDecode(decodedBody);

      if (data is Map<String, dynamic> && data.containsKey('has_orders')) {
        return data['has_orders'] == true;
      } else if (data is List && data.isNotEmpty) {
        return true; // ← 如果是訂單資料清單且有內容，視為有訂單
      } else {
        return false;
      }
    } else {
      throw Exception('查詢客戶訂單失敗: ${response.statusCode} ${response.body}');
    }
  }
}
