import 'dart:convert'; // 用於處理 JSON
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http; // HTTP 請求庫
import 'package:hive/hive.dart';

class LoginService {
  /// 登入方法，傳入手機號碼 (employee_phone) 和密碼 (password)
  Future<bool> login(String employeePhone, String password) async {
    try {
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;
      final databaseKey = ApplicationConfiguration.databaseKey;

      debugPrint('apiPrefix = $apiPrefix');
      debugPrint('xToken = $xToken');
      debugPrint('x-database-key = $databaseKey');

      final String apiUrl = '$apiPrefix/data/s3/BuyingLogin/Login';
      // 構建請求的 JSON 資料
      final Map<String, dynamic> requestBody = {
        'employee_phone': employeePhone,
        'password': password,
      };

      // 發送 POST 請求到遠端 API
      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'x-database-key': ApplicationConfiguration.databaseKey,
              'Content-Type': 'application/json;charset=utf-8',
              'accept': 'application/json',
              'x-token': xToken,
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 10)); // 超時設為 10 秒

      if (response.statusCode == 200) {
        // 解析伺服器回應資料
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));

        // 檢查伺服器回應的 message 是否為 "ok"
        if (responseData['message'] == 'ok') {
          // 打印伺服器返回的數據
          debugPrint('employee_name 員工姓名: ${responseData['employee_name']}');
          debugPrint('employee_phone 員工電話: ${responseData['employee_phone']}');
          debugPrint('face_id 臉書 ID: ${responseData['face_id']}');
          debugPrint('line_id Line ID: ${responseData['line_id']}');
          debugPrint('department_name 部門: ${responseData['department_name']}');

          // 儲存數據到 Hive
          final box = Hive.box('userBox');
          box.put('employee_name', responseData['employee_name']);
          box.put('employee_phone', responseData['employee_phone']);
          box.put('face_id', responseData['face_id']);
          box.put('line_id', responseData['line_id']);
          box.put('department_name', responseData['department_name']);
          box.put('x-database-key', ApplicationConfiguration.databaseKey);

          // debugPrint('Hive Box Content: ${box.toMap().toString()}');

          debugPrint('登入成功，數據已儲存到 Hive');
          return true;
        } else {
          // 伺服器回應失敗
          debugPrint('登入失敗: ${responseData['message']}');
          return false;
        }
      } else {
        // 處理非 200 狀態碼
        debugPrint('伺服器錯誤，狀態碼: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      // 捕捉例外錯誤
      debugPrint('發生錯誤: $e');
      return false;
    }
  }
}
