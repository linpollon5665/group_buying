import 'dart:convert';
import 'package:flutter/services.dart';

class ApplicationConfiguration {
  static final ApplicationConfiguration _instance =
      ApplicationConfiguration._internal();
  factory ApplicationConfiguration() => _instance;
  ApplicationConfiguration._internal();

  static String apiPrefix = "";
  static String token = "";
  static String xToken = "";
  static String databaseKey = "";
  static String gbname = "";
  static String gbdate = "";

  void setApiPrefix(bool model) {
    if (model) {
      apiPrefix = "http://192.168.2.40:8000";
    } else {
      apiPrefix = "http://114.33.173.51:27370";
    }
  }

  Future<void> loadModelFromEnv() async {
    try {
      // 加載環境檔案
      final envData =
          await rootBundle.loadString('lib/assets/setting/_env.json');
      final env = jsonDecode(envData);

      // 設置 ApiPrefix
      bool model = env['model'] ?? false; // 預設為 false
      setApiPrefix(model);

      // 設置 Token 和 x-Token
      token = env['token'] ?? ""; // 預設為空字串
      xToken = env['x-token'] ?? ""; // 預設為空字串

      gbname = env['gbname'] ?? ""; // 預設為空字串
      gbdate = env['gbdate'] ?? ""; // 預設為空字串

      // 設置 DatabaseKey
      databaseKey = env['database_key'] ?? ""; // 預設為 B1
    } catch (e) {
      throw Exception("無法加載環境設定檔案: $e");
    }
  }
}
