import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:group_buying/config/application_configuration.dart';
import 'package:group_buying/service/common/login_service.dart';
import 'package:group_buying/service/common/signal_service.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 背景圖片
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('lib/assets/images/logo/6677.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 主要內容
          const LoginForm(),
        ],
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  LoginFormState createState() => LoginFormState();
}

class LoginFormState extends State<LoginForm> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _captchaController = TextEditingController();
  final LoginService _loginService = LoginService();
  final SignalService _signalService = SignalService();
  String? _errorMessage;
  String _generatedCaptcha = "";
  bool _isPasswordHidden = true;
  Timer? _captchaTimer;
  bool? _serverStatus;
  final ApplicationConfiguration _config = ApplicationConfiguration();

  @override
  void initState() {
    super.initState();
    _generateCaptcha(); // 初始化時生成驗證碼
    _checkServerStatus(); // 初始化時檢查伺服器狀態
    // 每隔 5 分鐘檢查一次伺服器狀態
    Timer.periodic(const Duration(minutes: 5), (timer) {
      _checkServerStatus();
    });
    _config.loadModelFromEnv().then((_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _captchaTimer?.cancel(); // 結束時取消計時器
    super.dispose();
  }

  // 生成隨機 4 位英文文字及數字驗證碼
  void _generateCaptcha() {
    const String chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    final Random random = Random();
    setState(() {
      _generatedCaptcha =
          List.generate(4, (index) => chars[random.nextInt(chars.length)])
              .join();
    });

    // 設置驗證碼過期計時器
    _captchaTimer?.cancel();
    _captchaTimer = Timer(const Duration(seconds: 60), () {
      setState(() {
        _generatedCaptcha = "過期";
      });
    });
  }

  // 檢查伺服器狀態
  Future<void> _checkServerStatus() async {
    try {
      final response = await _signalService.getAll();
      if (response['message'] == 'ok') {
        setState(() {
          _serverStatus = true;
        });
      } else {
        setState(() {
          _serverStatus = false;
        });
      }
    } catch (e) {
      setState(() {
        _serverStatus = false;
      });
    }
  }

  // 登入邏輯
  void _login() async {
    final employeePhone = _phoneController.text.trim();
    final password = _passwordController.text.trim();
    final captcha = _captchaController.text.trim();

    if (employeePhone.isEmpty || password.isEmpty || captcha.isEmpty) {
      setState(() {
        _errorMessage = '請輸入有效的手機號碼、密碼和驗證碼';
      });
      return;
    }

    if (_generatedCaptcha == "逾期" || captcha != _generatedCaptcha) {
      setState(() {
        _errorMessage = '驗證碼錯誤或已過期，請重試';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
    });

    try {
      final success = await _loginService.login(employeePhone, password);
      if (!mounted) return;

      if (success) {
        Navigator.pushNamed(context, '/home');
      } else {
        setState(() {
          _errorMessage = '登入失敗，請確認帳號或密碼是否正確';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = '發生錯誤: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 背景圖片
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('lib/assets/images/logo/6677.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // 內容部分
        Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                children: [
                  const SizedBox(height: 80),
                  Row(
                    children: [
                      const Text(
                        '輸入手機 ：',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '請輸入手機號碼',
                            hintStyle: TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        '輸入密碼 ：',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _passwordController,
                          obscureText: _isPasswordHidden,
                          decoration: InputDecoration(
                            hintText: '請輸入密碼',
                            hintStyle: const TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordHidden
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordHidden = !_isPasswordHidden;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        '驗  證  碼 ：',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _captchaController,
                          keyboardType: TextInputType.text,
                          decoration: const InputDecoration(
                            hintText: '請輸入驗證碼',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 80,
                        height: 55,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          _generatedCaptcha,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.black),
                        onPressed: _generateCaptcha,
                      ),
                    ],
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
            // 底部按鈕
            Column(
              children: [
                Center(
                  child: ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 60, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      '登入 ${ApplicationConfiguration.databaseKey}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/register'); // 註冊頁面
                        },
                        child: const Text(
                          '註    冊',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // 伺服器狀態
                      Row(
                        children: [
                          const Text(
                            '伺服器狀態：',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold),
                          ),
                          Icon(
                            _serverStatus == true
                                ? Icons.check_circle
                                : Icons.error,
                            color: _serverStatus == true
                                ? Colors.green
                                : Colors.red,
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(
                              context, '/forget_the_password'); // 忘記密碼
                        },
                        child: const Text(
                          '忘記密碼',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
