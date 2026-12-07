import 'package:flutter/material.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/member.dart';
import 'package:it_feedback_app/member_repository.dart';
import 'package:it_feedback_app/role.dart';
import 'package:it_feedback_app/role_repository.dart';

class MemberPage extends StatefulWidget {
  final String title;
  const MemberPage({super.key, required this.title});

  @override
  State<StatefulWidget> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  List<Member> _members = [];
  List<Role> _roles = [];

  @override
  void initState() {
    super.initState();
    _loadRoles();
    _loadMembers();
  }

  void _loadRoles() async {
    var data = await RoleRepository.getRoles();
    if (!mounted) return;
    setState(() {
      _roles = data;
    });
  }

  void _loadMembers() async {
    try {
      var data = await MemberRepository.getMembers();
      if (!mounted) return;
      setState(() {
        _members = data;
      });
    } catch (e) {
      debugPrint('Error loading members: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text("MSSV / Mã CB")),
              DataColumn(label: Text("Họ đệm")),
              DataColumn(label: Text("Tên")),
              DataColumn(label: Text("Lớp / Đơn vị")),
              DataColumn(label: Text("Email")),
              DataColumn(label: Text("Vai trò")),
              DataColumn(label: Text("Thao tác")),
            ],
            rows: _members.map((item) {
              return DataRow(
                cells: [
                  DataCell(Text(item.studentCode ?? '')),
                  DataCell(Text(item.surname ?? '')),
                  DataCell(Text(item.givenName)),
                  DataCell(Text(item.className ?? '')),
                  DataCell(Text(item.email)),
                  DataCell(
                    _roles.isEmpty
                        ? Text(item.roleName ?? '')
                        : DropdownButton<int>(
                            value: item.roleId,
                            items: _roles.map((r) {
                              return DropdownMenuItem<int>(
                                value: r.id,
                                child: Text(r.name),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null && val != item.roleId) {
                                _onChangeRole(item.id, val);
                              }
                            },
                          ),
                  ),
                  DataCell(
                    ElevatedButton.icon(
                      onPressed: () => _onDelete(item.id),
                      label: const Text('Xóa'),
                      icon: const Icon(Icons.delete),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _onChangeRole(String id, int roleId) async {
    int ret = await MemberRepository.updateRole(id, roleId);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Cập nhật vai trò thành công');
      _loadMembers();
    }
  }

  void _onDelete(String id) async {
    try {
      int ret = await MemberRepository.delete(id);
      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Xóa thành viên thành công');
        _loadMembers();
      } else {
        showMessage(context, 'Xóa thất bại $ret');
      }
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Không thể xóa thành viên đã có dữ liệu ý kiến');
    }
  }
}
