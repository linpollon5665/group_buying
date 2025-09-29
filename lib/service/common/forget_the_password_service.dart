import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;

class ForgetThePasswordService {
  /// 用於查詢並修改密碼的方法
  static Future<void> putData(String employeePhone, String password) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;

    final String apiUrl =
        '$apiPrefix/data/s3/BuyingLogin/UpdatePassword'; // 替換為實際 API URL

    final Uri uri = Uri.parse(apiUrl);

    final Map<String, dynamic> requestBody = {
      'employee_phone': employeePhone,
      'password': password,
    };

    try {
      final response = await http.put(
        uri,
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        // 處理成功響應
        final responseData = jsonDecode(response.body);
        if (responseData['message'] == 'ok') {
          debugPrint('密碼修改成功: ${responseData['employee_phone']}');
        } else {
          throw Exception('Unexpected response: ${response.body}');
        }
      } else if (response.statusCode == 404) {
        throw Exception('用戶未找到，無法更新密碼');
      } else if (response.statusCode == 400) {
        throw Exception('請求格式錯誤，缺少必要欄位');
      } else {
        throw Exception('密碼修改失敗: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      // 處理例外情況
      throw Exception('請求失敗: $e');
    }
  }
}
