import 'package:flutter/material.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD4F4DC),
      appBar: AppBar(
        backgroundColor: Colors.lightBlueAccent, // 設定背景顏色
        centerTitle: true, // 將 AppBar 標題置中
        title: const Text(
          '隱私權條款',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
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
      body: const SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'group_buying APP 隱私保護政策',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16),
              Text(
                '隱私保護政策條款',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '1、資料蒐集與使用',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.1、本 APP 在您註冊、訂購商品或使用服務時，可能會蒐集以下個人資訊：',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.1.1、基本資料（姓名、電話號碼、電子郵件）。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.1.2、訂單資訊（購買記錄、付款方式）。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.1.3、設備與行為數據（IP 地址、瀏覽紀錄、使用偏好）。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.2、蒐集的資訊將用於：',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.2.1、訂單處理、客服支援及交易驗證。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.2.2、提供更好的個人化服務與行銷推廣。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '1.2.3、優化本 APP 的使用體驗及安全防護。',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                '2、個人資料的分享與保護',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '2.1、我們承諾不會出售或出租您的個人資訊，僅在以下情況下可能共享您的資料：',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '2.1.1、法律要求：當政府機關或執法機構依法律要求提供資料時。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '2.1.2、合作夥伴：與支付平台、物流業者等第三方共享，以完成交易或配送服務。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '2.1.3、業務轉移：如本 APP 進行合併、收購或資產轉讓，您的資訊可能會轉移給新業主。',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                '3、資料儲存與安全',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '3.1、我們採取技術性與管理性安全措施來保護您的個資，包括：',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '3.1.1、加密技術：使用 SSL/TLS 來保護資料傳輸安全。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '3.1.2、權限管控：限制內部人員存取您的個人資訊。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '3.1.3、定期稽核：檢查安全性漏洞，確保數據安全。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '3.2、但請注意，互聯網傳輸無法保證 100% 安全，使用者應妥善保管個人帳號與密碼。',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                '4、Cookies 與追蹤技術',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '4.1、本 APP 可能使用 Cookies 或類似技術來收集用戶行為數據，優化使用體驗。您可自行在裝置設定中關閉 Cookies，但這可能影響部分功能使用。',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                '5、用戶權利',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '5.1、您有權：',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '5.1.1、查詢或更正您的個人資料。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '5.1.2、請求刪除您的帳戶與相關資訊。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '5.1.3、取消訂閱行銷通知。',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '5.2、若需行使權利，請透過 APP 內客服聯繫我們。',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                '6、隱私政策變更',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '6.1、本政策可能不時更新，任何變更將在 APP 內公告，請定期查閱最新版本。',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                '7、聯絡我們',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '7.1、如有任何隱私問題，請透過以下方式聯繫我們：',
                style: TextStyle(height: 1.5),
              ),
              Text(
                '7.1.1、技術電話：0912139964',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
