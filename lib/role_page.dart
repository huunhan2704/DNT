import 'package:flutter/material.dart';
import 'package:it_feedback_app/role.dart';
import 'package:it_feedback_app/role_repository.dart';

class RolePage extends StatefulWidget {
  final String title;
  const RolePage({super.key, required this.title});

  @override
  State<RolePage> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  List<Role> _roles = [];

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  void _loadRoles() async {
    var data = await RoleRepository.getRoles();
    if (!mounted) return;
    setState(() {
      _roles = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView.builder(
        itemCount: _roles.length,
        itemBuilder: (context, index) {
          Role item = _roles[index];
          return ListTile(
            leading: CircleAvatar(child: Text(item.id.toString())),
            title: Text(item.name),
          );
        },
      ),
    );
  }
}
