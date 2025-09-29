import 'package:flutter/material.dart';
import 'package:group_buying/service/common/forget_the_password_service.dart';

class ForgetThePassword extends StatelessWidget {
  static const routeName = '/forget_the_password';

  const ForgetThePassword({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();

    return Scaffold(
      body: Stack(
        children: [
          // 背景圖片
          Positioned.fill(
            child: Image.asset(
              'lib/assets/images/logo/888.png',
              fit: BoxFit.cover,
            ),
          ),
          // 前景內容
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),
                  const Text(
                    '請輸入登入帳號手機號碼',
                    style: TextStyle(fontSize: 18, color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '手機號碼僅限台灣地區手機號碼',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      prefixIcon:
                          const Icon(Icons.phone, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 350),
                  const Text(
                    '請輸入想修改的密碼',
                    style: TextStyle(fontSize: 18, color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16.0, horizontal: 50.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context); // 返回上一頁
                          },
                          child: const Text(
                            '上一頁',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16.0, horizontal: 50.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          onPressed: () async {
                            String phone = phoneController.text.trim();
                            String password = passwordController.text.trim();

                            if (phone.isEmpty || password.isEmpty) {
                              if (!context.mounted) {
                                return; // 確保 BuildContext 有效
                              }
                              // 顯示警告對話框
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('提示'),
                                    content: const Text('請輸入完整的手機號碼和密碼'),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop(); // 關閉對話框
                                        },
                                        child: const Text('確定'),
                                      ),
                                    ],
                                  );
                                },
                              );
                              return;
                            }

                            try {
                              await ForgetThePasswordService.putData(
                                  phone, password);

                              if (!context.mounted) {
                                return; // 確保 BuildContext 有效
                              }
                              // 顯示成功對話框
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('成功'),
                                    content: const Text('密碼修改成功'),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop(); // 關閉對話框
                                          Navigator.pop(context); // 返回上一頁
                                        },
                                        child: const Text('確定'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            } catch (e) {
                              if (!context.mounted) {
                                return; // 確保 BuildContext 有效
                              }
                              // 顯示錯誤對話框
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('錯誤'),
                                    content: Text('密碼修改失敗: $e'),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop(); // 關閉對話框
                                        },
                                        child: const Text('確定'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            }
                          },
                          child: const Text(
                            '完    成',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
