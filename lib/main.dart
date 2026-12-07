import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:it_feedback_app/create_feedback_page.dart';
import 'package:it_feedback_app/details_page.dart';
import 'package:it_feedback_app/home_page.dart';
import 'package:it_feedback_app/login_page.dart';
import 'package:it_feedback_app/manage_feedback_page.dart';
import 'package:it_feedback_app/member_page.dart';
import 'package:it_feedback_app/my_feedback_page.dart';
import 'package:it_feedback_app/profile_page.dart';
import 'package:it_feedback_app/register_page.dart';
import 'package:it_feedback_app/role_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ý kiến Sinh viên - Khoa CNTT',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(title: 'Ý kiến SV - Khoa CNTT'),
        '/login': (context) => const LoginPage(title: 'Đăng nhập hệ thống'),
        '/register': (context) =>
            const RegisterPage(title: 'Đăng ký tài khoản Sinh viên'),
        '/role': (context) => const RolePage(title: 'Danh sách Vai trò'),
        '/member': (context) => const MemberPage(title: 'Quản lý Thành viên'),
        '/profile': (context) =>
            const ProfilePage(title: 'Thông tin Tài khoản'),
        '/details': (context) =>
            const DetailsPage(title: 'Chi tiết Ý kiến & Phản hồi'),
        '/create-feedback': (context) =>
            const CreateFeedbackPage(title: 'Gửi Ý kiến lên Khoa CNTT'),
        '/my-feedback': (context) =>
            const MyFeedbackPage(title: 'Ý kiến của tôi'),
        '/manage-feedback': (context) => const ManageFeedbackPage(
          title: 'Tiếp nhận & Phản hồi Ý kiến Khoa CNTT',
        ),
      },
    );
  }
}
