import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:it_feedback_app/db_helper.dart';
import 'package:it_feedback_app/member.dart';

class MemberRepository {
  static Future<int> add(Member obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('member', obj.toMap());
  }

  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('member', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> updateRole(String id, int roleId) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'roleID': roleId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<List<Member>> getMembers() async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleID = role.id";
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    return data.map(Member.fromMap).toList();
  }

  static Future<Member?> getMemberByEmail(String email) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleID = role.id WHERE email = ?";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [email]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }

  static Future<Member?> getMemberById(String id) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleID = role.id WHERE member.id = ?";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }
}
