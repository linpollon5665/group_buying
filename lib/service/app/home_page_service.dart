import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class HomepageService {
  // API URL，這裡使用你提供的 API 路徑

  // 用於從 API 獲取個案資料的方法
  Future<List<Map<String, dynamic>>> getdata() async {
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

      // API URL 添加 employee_name 作為查詢參數
      final requestUrl =
          '$apiPrefix/data/groupbuying/ProductSearch/search/employee/$employeeName';

      // 發送 GET 請求到 API
      final response = await http.get(
        Uri.parse(requestUrl),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json;charset=utf-8',
          'accept': 'application/json',
          'x-token': xToken,
        },
      );

      // 檢查請求是否成功
      if (response.statusCode == 200) {
        // 使用 UTF-8 解碼字節資料
        var decodedBody = utf8.decode(response.bodyBytes);
        // debugPrint('Decoded Response body: $decodedBody'); // 打印解碼後的完整回應

        // 解析回應的 JSON 資料
        var data = json.decode(decodedBody);

        // 打印解析後的 JSON 結構
        // debugPrint('Parsed JSON: $data');

        // 檢查返回的是否是 List 或 Map，根據 API 回應格式進行處理
        if (data is List) {
          // 如果返回的是 List，直接返回
          return data.cast<Map<String, dynamic>>();
        } else if (data is Map<String, dynamic>) {
          // 檢查具體的鍵，假設資料位於 'data' 鍵下
          if (data.containsKey('data')) {
            return List<Map<String, dynamic>>.from(data['data']);
          } else {
            throw Exception('Expected data not found in response');
          }
        } else {
          throw Exception('Unexpected data format');
        }
      } else {
        throw Exception(
            'Failed to load case data, status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching case data: $e');
      return [];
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
}
