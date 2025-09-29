import 'dart:convert';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;

class OrderManagementService {
  /// 獲取客戶數據的靜態方法
  Future<List<Map<String, dynamic>>> getCustomer() async {
    try {
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;
      // 替換為您的 API URL
      final response = await http.get(
        Uri.parse('$apiPrefix/data/groupbuying/CustomerOrder/ALL'),
        headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json;charset=utf-8',
          'accept': 'application/json',
          'x-token': xToken,
        },
      );

      if (response.statusCode == 200) {
        // 將返回的 JSON 數據轉換為 List<Map<String, dynamic>>
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((e) => e as Map<String, dynamic>).toList();
      } else {
        throw Exception('Failed to load customer data');
      }
    } catch (e) {
      throw Exception('Error fetching customer data: $e');
    }
  }

  /// 上傳訂單資料
  Future<void> postData(Map<String, dynamic> orderData) async {
    try {
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final xToken = ApplicationConfiguration.xToken;

      // API URL
      final url = Uri.parse('$apiPrefix/data/groupbuying/OrderManagement/');

      // HTTP headers
      final headers = {
        'x-database-key': ApplicationConfiguration.databaseKey,
        'Content-Type': 'application/json;charset=utf-8',
        'accept': 'application/json',
        'x-token': xToken,
      };

      // 發送 POST 請求
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(orderData),
      );

      // 處理回應
      if (response.statusCode != 200) {
        // 假設 201 表示成功
        throw Exception('上傳訂單失敗：${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      throw Exception('發生錯誤：$e');
    }
  }
}
