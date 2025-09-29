import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;

class RegisterService {
  Future<bool> putdata({
    required String employeeName,
    required String employeePhone,
    required String password, // 保留密碼參數
    String? faceId,
    String? lineId,
    String? departmentName,
  }) async {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    final xToken = ApplicationConfiguration.xToken;
    final String apiUrl = '$apiPrefix/data/s3/BuyingLogin/Register';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json',
          'x-token': xToken,
        },
        body: json.encode({
          'employee_name': employeeName,
          'employee_phone': employeePhone,
          'password': password, // 傳送密碼
          'face_id': faceId,
          'line_id': lineId,
          'department_name': departmentName,
        }),
      );

      if (response.statusCode == 200) {
        return true; // 成功返回 true
      } else if (response.statusCode == 400) {
        // 特殊錯誤處理，如手機號碼已註冊
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        if (responseBody['detail'] == "手機號碼已經註冊過了") {
          debugPrint("手機號碼已經註冊過了");
        } else {
          debugPrint("錯誤訊息: ${responseBody['detail']}");
        }
        return false;
      } else {
        // 其他狀態碼錯誤處理
        debugPrint("伺服器錯誤: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint("請求時發生錯誤: $e");
      return false;
    }
  }
}
