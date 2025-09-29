import 'package:flutter/material.dart';

class MembershipTerms extends StatelessWidget {
  static const routeName = '/membership-terms';

  const MembershipTerms({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD4F4DC),
      appBar: AppBar(
        automaticallyImplyLeading: false, // 拿掉返回上頁的按鈕
        backgroundColor: Colors.lightBlueAccent, // 設定背景顏色
        centerTitle: true, // 將 AppBar 標題置中
        title: const Text(
          '詳讀註冊條款',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GroupBuying APP 會員註冊之同意條款',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '會員條款',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '1、接受條款',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '1.1、歡迎使用本團購 APP（以下簡稱「本 APP」）。當您註冊並使用本 APP 時，即表示您已閱讀、理解並同意遵守本註冊條款及隱私政策。若您不同意本條款，請勿使用本 APP。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '2、服務內容',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '2.1、本 APP 提供團購商品資訊、訂購、付款及其他相關服務。本 APP 有權隨時修改或暫停部分或全部功能，而無需事先通知。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '3、註冊與帳戶安全',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '3.1、您必須提供真實、準確、完整的個人資訊進行註冊，並負責維護帳戶資訊的更新。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '3.2、您應妥善保管帳號與密碼，並對所有透過該帳號進行的活動負全責。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '3.3、若發現帳戶異常或遭未經授權使用，請立即通知本 APP。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '4、使用者行為規範',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '4.1、使用者不得：',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '4.1.1、使用本 APP 進行任何違法行為，包括但不限於詐欺、洗錢等。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '4.1.2、發佈或傳播不當、攻擊性、違反公共秩序或善良風俗的內容。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '4.1.3、以機器人或自動化工具批量操作本 APP。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '4.1.4、干擾或損害本 APP 服務的正常運作。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '4.2、如使用者違反上述規範，本 APP 有權終止或限制使用者的帳戶，並依法追究責任。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '5、訂單與付款',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '5.1、使用者須按照 APP 指示提交訂單並完成付款，所有交易均視為最終確定，除法律規定或平台政策允許，否則不得取消或更改。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '5.2、若訂單因不可抗力因素導致無法履行，本 APP 將協助退款或更換商品。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '6、退貨與退款',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '6.1、退貨與退款須依據各團購專案的規定辦理。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '6.2、若商品有瑕疵，請於指定期限內提出申請，並提供相關證明。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '7、免責聲明',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '7.1、本 APP 主要作為團購交易平台，不對商品品質、數量或交付負責，所有交易風險由使用者自行承擔。',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '7.2、本 APP 對於因技術故障、黑客攻擊、不可抗力等因素導致的服務中斷、數據遺失等，不承擔賠償責任。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '8、條款變更',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '8.1、本 APP 有權隨時修改本條款，修改後將於 APP 內公告，您應定期查閱最新條款。繼續使用本 APP 即表示您同意更新後的條款。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '9、聯絡我們',
                style: TextStyle(height: 1.5),
              ),
              const Text(
                '9.1、如有任何問題，請透過 0912139964 聯繫我們。',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),

              // 其他條款內容...
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/register');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlueAccent,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32.0, vertical: 12.0),
                  ),
                  child: const Text(
                    '我同意',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
