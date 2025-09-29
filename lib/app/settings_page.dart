import 'dart:io';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  SettingsPageState createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  bool _isExporting = false;

  // 定義 API 端點
  late final Map<String, String> apiEndpoints;

  @override
  void initState() {
    super.initState();
    String apiPrefix = ApplicationConfiguration.apiPrefix;
    apiEndpoints = {
      'ordermanagement': '$apiPrefix/data/groupbuying/OrderManagement/ALL',
      'customerorder': '$apiPrefix/data/groupbuying/CustomerOrder/ALL',
      'productsearch': '$apiPrefix/data/groupbuying/ProductSearch/ALL',
      'buyinglogin': '$apiPrefix/data/s3/BuyingLogin/ALL',
    };
  }

  // 取得 API 資料
  Future<List<Map<String, dynamic>>> _fetchData(String url) async {
    final xToken = ApplicationConfiguration.xToken;

    // HTTP headers
    final headers = {
      'x-database-key': ApplicationConfiguration.databaseKey,
      'Content-Type': 'application/json;charset=utf-8',
      'accept': 'application/json',
      'x-token': xToken,
    };

    // 發送 API 請求
    final response = await http.get(Uri.parse(url), headers: headers);

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(
          json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('無法載入 $url 的資料，錯誤碼: ${response.statusCode}');
    }
  }

  // 匯出 Excel
  Future<void> _exportToExcel() async {
    setState(() {
      _isExporting = true;
    });

    try {
      var excel = Excel.createExcel();
      for (var entry in apiEndpoints.entries) {
        String tableName = entry.key;
        String apiUrl = entry.value;
        List<Map<String, dynamic>> data = await _fetchData(apiUrl);

        Sheet sheetObject = excel[tableName];

        if (data.isNotEmpty) {
          sheetObject
              .appendRow(data.first.keys.map((e) => TextCellValue(e)).toList());
          for (var row in data) {
            sheetObject.appendRow(
                row.values.map((e) => TextCellValue(e.toString())).toList());
          }
        }
      }

      Directory? directory =
          await getApplicationDocumentsDirectory(); // 改為更兼容的路徑
      String filePath = '${directory.path}/database_export.xlsx';

      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(excel.encode()!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Excel 檔案已儲存至: $filePath')),
      );

      Share.shareXFiles([XFile(filePath)], text: '這是您的資料匯出結果');
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('匯出失敗：$e')),
      );
    }

    if (!mounted) return;

    setState(() {
      _isExporting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.indigoAccent,
          title: const Text(
            '關於本程式',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
            ),
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shadowColor: Colors.black, // 陰影顏色
                    elevation: 5, // 陰影高度
                    side: const BorderSide(
                        color: Colors.lightBlueAccent, width: 2), // 邊框樣式
                  ),
                  onPressed: _isExporting ? null : _exportToExcel,
                  child: _isExporting
                      ? const CircularProgressIndicator()
                      : const Text(
                          '匯出EXCEL檔案(手機才能使用)',
                          style: TextStyle(
                            color: Colors.black,
                          ),
                        ),
                ),
              ),
              const Divider(), // 添加分隔線
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    '團購APP  使用條款',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // 讓文字靠左對齊
                  children: [
                    Text(
                      '${ApplicationConfiguration.gbname}使用條款\n\n'
                      '免費使用APP程式及資料庫日期：\n${ApplicationConfiguration.gbdate}\n\n',
                      textAlign: TextAlign.left,
                    ),
                    const Text(
                      '1.    接受條款\n'
                      '1.1  使用本應用程式（以下簡稱「本 APP」）即表示您同意遵守本使用條款及相關法規。\n'
                      '1.2  免費使用政策：\n'
                      '**  前二年 APP 及資料庫(代管)可免費使用及可提出修改、增加APP功能。\n'
                      '**  第三年以後 APP 免費使用，資料庫可選擇代管(需收費)或團購商家自行架設(需收費)；提出修改或增加功能等需另付費用。\n'
                      '1.3  團購商家若希望自行架設資料庫，需支付額外費用，具體收費標準請洽林先生。\n\n'
                      '2.    服務內容\n'
                      '2.1  本 APP 僅提供團購商品相關服務，並可能不時更新功能。\n'
                      '2.2  本 APP 僅作為資訊平台，不直接參與交易，所有交易行為皆由團購商家自行負責。\n\n'
                      '3.    使用者責任\n'
                      '3.1  使用者需提供準確的個人資訊。\n'
                      '3.2  使用者不得利用本APP從事非法活動或違反公共秩序的行為。\n'
                      '3.3  若發現異常活動，本APP有權暫停或終止服務。\n\n'
                      '4.    訂單與付款\n'
                      '4.1  所有交易均由各團購商家自行處理，本 APP 僅作為資訊媒介，不介入支付或貨品配送。\n'
                      '4.2  若使用者對訂單、付款或交貨有爭議，應直接與相關團購商家聯繫處理。\n\n'
                      '5.    退款與退貨\n'
                      '5.1  退款與退貨政策依據各團購商家的規定辦理，本 APP 不負責退款或商品退換事宜。\n\n'
                      '6.    資料保護與隱私\n'
                      '6.1  我們重視您的個資安全，詳細隱私政策請參閱《隱私權政策》。\n'
                      '6.2  本APP將妥善保存您的資料，不會任意洩露給第三方。\n\n'
                      '7.    服務中斷與變更\n'
                      '7.1  本APP保留修改、暫停或終止部分或全部服務的權利，無需另行通知。\n'
                      '7.2  因不可抗力因素導致的服務中斷，本APP不負賠償責任。\n'
                      '7.3  若發生系統維護、軟體更新或其他技術因素導致暫時性中斷，我們將盡力提前通知使用者。\n\n'
                      '8.    免責聲明\n'
                      '8.1  本APP不對團購商家因使用本服務所產生的直接或間接損害承擔責任。\n'
                      '8.2  商品資訊與服務由團購商家提供，本APP不對其操作、準確性負責。\n'
                      '8.3  任何因使用本 APP 服務所產生的損失（包括但不限於營業損失、資料遺失、系統故障等），本 APP 不承擔任何賠償責任。\n\n'
                      '9.    條款修改\n'
                      '9.1  本APP保留隨時修改本使用條款的權利。\n'
                      '9.2  繼續使用本APP即表示您同意更新後的條款。\n\n'
                      '10.   聯繫我們\n'
                      '10.1 若有任何問題或技術支援需求，請聯繫：林先生 0912139964（技術支援）。',
                      textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
