import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:it_feedback_app/db_helper.dart';
import 'package:it_feedback_app/feedback_item.dart';

class FeedbackRepository {
  static const String _baseSelect = """
    SELECT feedbackItem.*,
           subCategory.name AS subCategoryName,
           category.name AS categoryName,
           category.icon AS categoryIcon,
           status.name AS statusName,
           member.givenName,
           member.surname,
           member.studentCode,
           member.className,
           (SELECT COUNT(*) FROM feedbackReply WHERE feedbackReply.feedbackId = feedbackItem.id) AS replyCount,
           (SELECT replyContent FROM feedbackReply WHERE feedbackReply.feedbackId = feedbackItem.id ORDER BY feedbackReply.id DESC LIMIT 1) AS latestReply
    FROM feedbackItem
    JOIN subCategory ON feedbackItem.subCategoryId = subCategory.id
    JOIN category ON subCategory.categoryId = category.id
    JOIN status ON feedbackItem.statusId = status.id
    JOIN member ON feedbackItem.memberId = member.id
  """;

  static Future<int> add(FeedbackItem obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('feedbackItem', obj.toMap());
  }

  static Future<int> updateStatus(int id, int statusId) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'feedbackItem',
      {'statusId': statusId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> updateContent({
    required int id,
    required String title,
    required String content,
    required String? location,
    required String priority,
  }) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'feedbackItem',
      {
        'title': title,
        'content': content,
        'location': location,
        'priority': priority,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    await db.delete('feedbackReply', where: 'feedbackId = ?', whereArgs: [id]);
    return await db.delete('feedbackItem', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<FeedbackItem>> getFeedbacks() async {
    Database db = await DbHelper.instance.database;
    String sql = "$_baseSelect ORDER BY feedbackItem.id DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    return data.map(FeedbackItem.fromMap).toList();
  }

  static Future<List<FeedbackItem>> getFeedbacksByCategory(int id) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "$_baseSelect WHERE subCategory.categoryId = ? ORDER BY feedbackItem.id DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    return data.map(FeedbackItem.fromMap).toList();
  }

  static Future<List<FeedbackItem>> getFeedbacksBySubCategories(
    List<int> ids,
  ) async {
    if (ids.isEmpty) return getFeedbacks();
    Database db = await DbHelper.instance.database;
    String placeholders = List.filled(ids.length, '?').join(', ');
    String sql =
        "$_baseSelect WHERE feedbackItem.subCategoryId IN ($placeholders) ORDER BY feedbackItem.id DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, ids);
    return data.map(FeedbackItem.fromMap).toList();
  }

  static Future<List<FeedbackItem>> getFeedbacksByStatus(int statusId) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "$_baseSelect WHERE feedbackItem.statusId = ? ORDER BY feedbackItem.id DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [statusId]);
    return data.map(FeedbackItem.fromMap).toList();
  }

  static Future<List<FeedbackItem>> getFeedbacksByMember(
    String memberId,
  ) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "$_baseSelect WHERE feedbackItem.memberId = ? ORDER BY feedbackItem.id DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [memberId]);
    return data.map(FeedbackItem.fromMap).toList();
  }

  static Future<FeedbackItem?> getFeedback(int id) async {
    Database db = await DbHelper.instance.database;
    String sql = "$_baseSelect WHERE feedbackItem.id = ?";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    if (data.isNotEmpty) {
      return FeedbackItem.fromMap(data.first);
    }
    return null;
  }

  static Future<List<FeedbackItem>> getFeedbacksRelation(
    FeedbackItem item,
  ) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "$_baseSelect WHERE feedbackItem.subCategoryId = ? AND feedbackItem.id != ? ORDER BY feedbackItem.id DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [
      item.subCategoryId,
      item.id,
    ]);
    return data.map(FeedbackItem.fromMap).toList();
  }
}
