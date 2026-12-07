import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:it_feedback_app/member.dart';

class SessionHelper {
  static Future<bool> save(Member member) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('memberid', member.id);
      await prefs.setString('role', member.roleName ?? '');
      await prefs.setString('email', member.email);
      await prefs.setString(
        'fullName',
        '${member.surname ?? ''} ${member.givenName}'.trim(),
      );
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  static Future<String?> get memberId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('memberid');
  }

  static Future<String?> get role async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('role');
  }

  static Future<String?> get email async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('email');
  }

  static Future<String?> get fullName async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('fullName');
  }

  static Future<void> delete() async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    await shared.clear();
  }
}
