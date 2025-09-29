// service/member_information_service.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class EditEmployeeInformationService {
  Future<Map<String, String>> getdata() async {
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

      final apiUrl =
          '$apiPrefix/data/s3/BuyingLogin/search/employee/$employeeName';

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json;charset=utf-8',
          'accept': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode == 200) {
        var decodedBody = utf8.decode(response.bodyBytes);
        var dataList = json.decode(decodedBody) as List<dynamic>;

        if (dataList.isNotEmpty) {
          var data = dataList.first as Map<String, dynamic>;
          debugPrint('$data');
          return {
            'id': data['id'].toString(),
            'department_name': data['department_name'] ?? '',
            'employee_name': data['employee_name'] ?? '',
            'face_id': data['face_id'] ?? '',
            'password': data['password'] ?? '',
            'employee_phone': data['employee_phone'] ?? '',
            'line_id': data['line_id'] ?? '',
          };
        } else {
          throw Exception('No data found for employee');
        }
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }

  /// 更新數據
  Future<void> updateData(String key, String value) async {
    try {
      // 獲取 Hive 中存儲的 `employee_name`
      final box = Hive.box('userBox');
      final employeeName = box.get('employee_name', defaultValue: '');

      if (employeeName.isEmpty) {
        throw Exception('Employee name not found in Hive storage');
      }

      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      final apiUrl = '$apiPrefix/data/s3/BuyingLogin/UpdateByEmployeeName';

      // 構建請求體
      final requestBody = {
        'employee_name': employeeName,
        key: value, // 動態傳入需要更新的欄位
      };

      final response = await http.put(
        Uri.parse(apiUrl),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json;charset=utf-8',
          'accept': 'application/json',
          'x-token': xToken,
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        var decodedBody = utf8.decode(response.bodyBytes);
        debugPrint('Response Body: $decodedBody');
        var data = json.decode(decodedBody);
        debugPrint('Update Successful: $data');
      } else {
        debugPrint(
            'Failed to update data: ${response.statusCode} ${response.reasonPhrase}');
        throw Exception(
            'Failed to update data: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('Error updating data: $e');
      throw Exception('Error updating data: $e');
    }
  }
}
