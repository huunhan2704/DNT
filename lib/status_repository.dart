import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:it_feedback_app/db_helper.dart';
import 'package:it_feedback_app/status.dart';

class StatusRepository {
  static Future<List<Status>> getStatuses() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query('status');
    return data.map(Status.fromMap).toList();
  }
}
