import 'dart:convert';
import 'dart:io';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;

class SignalService {
  late final String _baseUrl;
  late final String _xToken;

  SignalService() {
    final apiPrefix = ApplicationConfiguration.apiPrefix;
    _xToken = ApplicationConfiguration.xToken;
    _baseUrl = '$apiPrefix/data/groupbuying/Signal/GetAll';
  }

  Future<Map<String, dynamic>> getAll() async {
    final url = Uri.parse(_baseUrl);

    final headers = {
      'x-database-key': ApplicationConfiguration.databaseKey,
      'Content-Type': 'application/json',
      'x-token': _xToken,
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> responseBody = json.decode(response.body);
        if (responseBody.isNotEmpty &&
            responseBody[0] is Map<String, dynamic>) {
          return responseBody[0] as Map<String, dynamic>;
        } else {
          throw const FormatException('伺服器回應格式不正確');
        }
      } else {
        throw HttpException('伺服器回應錯誤：${response.statusCode}');
      }
    } catch (e) {
      throw Exception('無法連接到伺服器：$e');
    }
  }
}
