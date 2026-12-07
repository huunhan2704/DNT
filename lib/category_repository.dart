import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:it_feedback_app/db_helper.dart';
import 'package:it_feedback_app/category.dart';

class CategoryRepository {
  static Future<List<Category>> getCategories() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query('category');
    return data.map(Category.fromMap).toList();
  }
}
