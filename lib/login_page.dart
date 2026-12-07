import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/member.dart';
import 'package:it_feedback_app/member_repository.dart';
import 'package:it_feedback_app/session_helper.dart';

class LoginPage extends StatefulWidget {
  final String title;
  const LoginPage({super.key, required this.title});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemo(String email) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = '123456';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Hệ thống Tiếp nhận Ý kiến Sinh viên - Khoa CNTT',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email sinh viên / cán bộ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mật khẩu',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _onCancel,
                        label: const Text('Hủy'),
                        icon: const Icon(Icons.cancel),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: _onLogin,
                        label: const Text('Đăng nhập'),
                        icon: const Icon(Icons.login),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Divider(),
                  const Text(
                    'Tài khoản mẫu để kiểm thử nhanh (Mật khẩu: 123456):',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.school, size: 18),
                        label: const Text('SV: sv@cntt.edu.vn'),
                        onPressed: () => _fillDemo('sv@cntt.edu.vn'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.person, size: 18),
                        label: const Text('GV: gv@cntt.edu.vn'),
                        onPressed: () => _fillDemo('gv@cntt.edu.vn'),
                      ),
                      ActionChip(
                        avatar: const Icon(
                          Icons.admin_panel_settings,
                          size: 18,
                        ),
                        label: const Text('Khoa: admin@cntt.edu.vn'),
                        onPressed: () => _fillDemo('admin@cntt.edu.vn'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Vui lòng nhập đầy đủ Email và Mật khẩu';
      });
      return;
    }

    Member? member = await MemberRepository.getMemberByEmail(email);
    if (member == null) {
      if (!mounted) return;
      setState(() {
        _error = 'Email không tồn tại trong hệ thống';
      });
    } else {
      if (BCrypt.checkpw(password, member.password)) {
        _error = null;
        await SessionHelper.save(member);
        if (!mounted) return;
        showMessage(context, 'Đăng nhập thành công');
        Navigator.pop(context, true);
      } else {
        if (!mounted) return;
        setState(() {
          _error = 'Mật khẩu không chính xác';
        });
      }
    }
  }
}
