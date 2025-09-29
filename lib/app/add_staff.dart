import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:group_buying/common/membership_terms.dart';
import 'package:group_buying/common/privacy_policy.dart';
import 'package:group_buying/service/common/register_service.dart';

class AddStaff extends StatefulWidget {
  const AddStaff({super.key});

  @override
  RegisterState createState() => RegisterState();
}

class RegisterState extends State<AddStaff> {
  final TextEditingController employeeNameController = TextEditingController();
  final TextEditingController employeePhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController faceIdController = TextEditingController();
  final TextEditingController lineIdController = TextEditingController();
  final TextEditingController departmentNameController =
      TextEditingController();

  bool agreeToTerms = false;
  bool isLoading = false; // 加入 loading 狀態

  void register() async {
    final String employeeName = employeeNameController.text.trim();
    final String employeePhone = employeePhoneController.text.trim();
    final String password = passwordController.text.trim();
    final String faceId = faceIdController.text.trim();
    final String lineId = lineIdController.text.trim();
    final String departmentName = departmentNameController.text.trim();

    if (employeeName.isEmpty || employeePhone.isEmpty || password.isEmpty) {
      if (!mounted) return; // 確保 BuildContext 仍然有效
      showDialog(
        context: context,
        builder: (context) => const AlertDialog(
          title: Text('錯誤'),
          content: Text('姓名、手機號碼與密碼為必填欄位'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true; // 開始 loading
    });

    try {
      final success = await RegisterService().putdata(
        employeeName: employeeName,
        employeePhone: employeePhone,
        password: password,
        faceId: faceId,
        lineId: lineId,
        departmentName: departmentName,
      );

      if (!mounted) return; // 確保 BuildContext 仍然有效

      setState(() {
        isLoading = false; // 結束 loading
      });

      if (success) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('成功'),
            content: const Text('新增成功！'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/staff_information');
                },
                child: const Text('確定'),
              ),
            ],
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (context) => const AlertDialog(
            title: Text('錯誤'),
            content: Text('新增失敗，請稍後再試。'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return; // 確保 BuildContext 仍然有效

      setState(() {
        isLoading = false; // 結束 loading
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('錯誤'),
          content: Text('發生異常: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
        title: const Text(
          '新增員工資料',
          style: TextStyle(fontSize: 24, color: Colors.white),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildInputField('姓名 *', employeeNameController, '請輸入姓名'),
                buildInputField('手機號碼 *', employeePhoneController, '請輸入手機號碼',
                    TextInputType.phone),
                buildInputField('密碼 *', passwordController, '請輸入密碼',
                    TextInputType.text, true),
                buildInputField('臉書ID', faceIdController, '請輸入臉書ID'),
                buildInputField('LineID', lineIdController, '請輸入LineID'),
                buildInputField('部門名稱 *', departmentNameController, '請輸入部門名稱'),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: agreeToTerms,
                      onChanged: (value) {
                        setState(() {
                          agreeToTerms = value ?? false;
                        });
                      },
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: '我已詳讀並同意',
                          style: const TextStyle(color: Colors.black),
                          children: [
                            TextSpan(
                              text: '註冊條款',
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const MembershipTerms(),
                                    ),
                                  );
                                },
                            ),
                            const TextSpan(text: '、'),
                            TextSpan(
                              text: '隱私保護政策',
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const PrivacyPolicy(),
                                    ),
                                  );
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: ElevatedButton(
                    onPressed: agreeToTerms ? register : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: agreeToTerms ? Colors.blue : Colors.grey,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 100, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '確定',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(), // 請求進行中顯示 loading
            ),
        ],
      ),
    );
  }

  Widget buildInputField(
    String label,
    TextEditingController controller,
    String hintText, [
    TextInputType inputType = TextInputType.text,
    bool obscureText = false,
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            child: Text(label),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: inputType,
              obscureText: obscureText,
              decoration: InputDecoration(
                hintText: hintText,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
