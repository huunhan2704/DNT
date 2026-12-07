import 'package:flutter/material.dart';
import 'package:it_feedback_app/member.dart';
import 'package:it_feedback_app/member_repository.dart';
import 'package:it_feedback_app/session_helper.dart';

class ProfilePage extends StatefulWidget {
  final String title;
  const ProfilePage({super.key, required this.title});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Member? _member;

  void _loadMember() async {
    String? memberId = await SessionHelper.memberId;
    if (memberId != null) {
      Member? obj = await MemberRepository.getMemberById(memberId);
      if (!mounted) return;
      if (obj != null) {
        setState(() {
          _member = obj;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMember();
  }

  TableRow _buildRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(value),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _member == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Table(
                border: TableBorder.all(color: Colors.grey.shade300),
                columnWidths: const {
                  0: FixedColumnWidth(160),
                  1: FlexColumnWidth(),
                },
                children: [
                  _buildRow('Mã định danh (Id)', _member!.id),
                  _buildRow('MSSV / Mã cán bộ', _member!.studentCode ?? ''),
                  _buildRow('Lớp / Đơn vị', _member!.className ?? ''),
                  _buildRow('Email', _member!.email),
                  _buildRow('Họ và tên đệm', _member!.surname ?? ''),
                  _buildRow('Tên', _member!.givenName),
                  _buildRow('Vai trò (Role)', _member!.roleName ?? ''),
                ],
              ),
            ),
    );
  }
}
