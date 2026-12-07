import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/member.dart';
import 'package:it_feedback_app/member_repository.dart';
import 'package:it_feedback_app/role.dart';
import 'package:it_feedback_app/role_repository.dart';

class RegisterPage extends StatefulWidget {
  final String title;
  const RegisterPage({super.key, required this.title});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _studentCodeController = TextEditingController();
  final _classNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _givenNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _studentCodeController.dispose();
    _classNameController.dispose();
    _surnameController.dispose();
    _givenNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              child: Column(
                children: [
                  TextFormField(
                    controller: _studentCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Mã số sinh viên (VD: 1250080122)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _classNameController,
                    decoration: const InputDecoration(
                      labelText: 'Lớp sinh hoạt (VD: 12DHCNPM02)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _surnameController,
                    decoration: const InputDecoration(
                      labelText: 'Họ và tên đệm (Surname)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _givenNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên (Given Name)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email sinh viên',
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
                        onPressed: _onRegister,
                        label: const Text('Đăng ký'),
                        icon: const Icon(Icons.save),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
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

  void _onRegister() async {
    setState(() {
      _error = null;
    });

    String email = _emailController.text.trim();
    String rawPassword = _passwordController.text.trim();
    String givenName = _givenNameController.text.trim();

    if (email.isEmpty || rawPassword.isEmpty || givenName.isEmpty) {
      setState(() {
        _error = 'Vui lòng nhập đầy đủ Tên, Email và Mật khẩu';
      });
      return;
    }

    try {
      Role? role = await RoleRepository.getRoleByName('student');
      if (role == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Không tìm thấy vai trò "student"';
        });
        return;
      }

      String password = BCrypt.hashpw(rawPassword, BCrypt.gensalt());

      Member obj = Member(
        id: Helper.randomString(32),
        roleId: role.id,
        roleName: role.name,
        studentCode: _studentCodeController.text.trim(),
        className: _classNameController.text.trim(),
        email: email,
        password: password,
        givenName: givenName,
        surname: _surnameController.text.trim(),
      );

      int ret = await MemberRepository.add(obj);
      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Đăng ký tài khoản sinh viên thành công');
        _studentCodeController.clear();
        _classNameController.clear();
        _surnameController.clear();
        _givenNameController.clear();
        _emailController.clear();
        _passwordController.clear();
        Navigator.pop(context, true);
      } else {
        setState(() {
          _error = 'Đăng ký thất bại';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Đăng ký thất bại (Email có thể đã tồn tại): $e';
      });
    }
  }
}
