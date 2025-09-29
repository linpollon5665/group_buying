# group_buying

DATABASES = {
    "B1": DatabaseS3(),  //團購原程式碼
    "db1": DatabaseDB1(),
    "db2": DatabaseDB2(),
    "db3": DatabaseDB3(),
    "db4": DatabaseDB4(),
    "db5": DatabaseDB5(),
}

flutter clean
flutter pub get
flutter build apk --release

flutter build appbundle --release


##api datetime 移除中間 T //放在 model 下方

class Config:
        json_encoders = {
            datetime: lambda v: v.strftime('%Y-%m-%d %H:%M:%S') if v else None
        }

A new Flutter project.

flutter create my_new_project

// api 使用動態的 ApiPrefix 和 Token

      await ApplicationConfiguration().loadModelFromEnv();
      final apiPrefix = ApplicationConfiguration.apiPrefix;
      final token = ApplicationConfiguration.token;
      final xToken = ApplicationConfiguration.xToken;
      final databaseKey = ApplicationConfiguration.databaseKey;

      headers: {
          'x-database-key': ApplicationConfiguration.databaseKey,
          'Content-Type': 'application/json;charset=utf-8',
          'accept': 'application/json',
          'x-token': xToken,
        },

// 顯示團購名稱

"B1": "逸品團購",
"db1": "真好吃團購",
   "gbdate": "2025/01/01 - 2026/12/31",
   "db2": "好好買團購",
   "gbdate": "2026/01/01 - 2027/12/31",
   "db3": "一直買團購",
   "gbdate": "2027/01/01 - 2028/12/31",
   "db4": "用力買團購",
   "gbdate": "2028/01/01 - 2029/12/31",
   "db5": "大買特買團購",
   "gbdate": "2029/01/01 - 2030/12/31"
   

   final ApplicationConfiguration _config = ApplicationConfiguration();

   在 initState 方法中載入環境設定：
   @override
    void initState() {
    super.initState();
    _config.loadModelFromEnv().then((_) {
        setState(() {});
    });
    }
   
   ${ApplicationConfiguration.databaseKey}

   
## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
