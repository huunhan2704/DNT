import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:it_feedback_app/db_helper.dart';
import 'package:it_feedback_app/feedback_reply.dart';

class FeedbackReplyRepository {
  static Future<int> add(FeedbackReply obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('feedbackReply', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('feedbackReply', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<FeedbackReply>> getRepliesByFeedback(
    int feedbackId,
  ) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT feedbackReply.*,
             member.givenName,
             member.surname,
             role.name AS roleName
      FROM feedbackReply
      JOIN member ON feedbackReply.memberId = member.id
      JOIN role ON member.roleID = role.id
      WHERE feedbackReply.feedbackId = ?
      ORDER BY feedbackReply.id ASC
    """;
    List<Map<String, Object?>> data = await db.rawQuery(sql, [feedbackId]);
    return data.map(FeedbackReply.fromMap).toList();
  }
}
