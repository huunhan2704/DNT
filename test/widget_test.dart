import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:it_feedback_app/category_repository.dart';
import 'package:it_feedback_app/feedback_item.dart';
import 'package:it_feedback_app/feedback_reply.dart';
import 'package:it_feedback_app/feedback_reply_repository.dart';
import 'package:it_feedback_app/feedback_repository.dart';
import 'package:it_feedback_app/main.dart';
import 'package:it_feedback_app/member_repository.dart';
import 'package:it_feedback_app/role_repository.dart';
import 'package:it_feedback_app/status_repository.dart';
import 'package:it_feedback_app/sub_category_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    SharedPreferences.setMockInitialValues({});
  });

  test('Database seeds roles, members, categories, statuses, and feedbacks', () async {
    final roles = await RoleRepository.getRoles();
    expect(roles.length, 3);

    final categories = await CategoryRepository.getCategories();
    expect(categories.length, 4);

    final subCategories = await SubCategoryRepository.getSubCategories();
    expect(subCategories.length, 10);

    final statuses = await StatusRepository.getStatuses();
    expect(statuses.length, 5);

    final admin = await MemberRepository.getMemberByEmail('admin@cntt.edu.vn');
    expect(admin, isNotNull);
    expect(admin!.roleName, 'admin');
    expect(BCrypt.checkpw('123456', admin.password), isTrue);

    final student = await MemberRepository.getMemberByEmail('sv@cntt.edu.vn');
    expect(student, isNotNull);
    expect(student!.roleName, 'student');

    final feedbacks = await FeedbackRepository.getFeedbacks();
    expect(feedbacks.length, greaterThanOrEqualTo(6));
  });

  test('Student can submit feedback and Faculty can reply & update status', () async {
    final student = await MemberRepository.getMemberByEmail('sv@cntt.edu.vn');
    final admin = await MemberRepository.getMemberByEmail('admin@cntt.edu.vn');

    final newId = await FeedbackRepository.add(
      FeedbackItem(
        memberId: student!.id,
        subCategoryId: 4,
        statusId: 1,
        title: 'Đề xuất cài thêm VS Code Extension Flutter tại phòng PM03',
        content: 'Nhờ Khoa cài đặt sẵn extension Dart & Flutter cho máy phòng PM03.',
        location: 'Phòng máy PM03',
        priority: 'Quan trọng',
        isAnonymous: 0,
      ),
    );
    expect(newId, greaterThan(0));

    final replyId = await FeedbackReplyRepository.add(
      FeedbackReply(
        feedbackId: newId,
        memberId: admin!.id,
        replyContent: 'Tổ kỹ thuật đã cập nhật image phòng máy PM03.',
      ),
    );
    expect(replyId, greaterThan(0));

    final updated = await FeedbackRepository.updateStatus(newId, 4);
    expect(updated, 1);

    final loaded = await FeedbackRepository.getFeedback(newId);
    expect(loaded, isNotNull);
    expect(loaded!.statusName, 'Đã phản hồi');
    expect(loaded.replyCount, 1);

    final deleted = await FeedbackRepository.delete(newId);
    expect(deleted, 1);
  });

  testWidgets('MainApp renders HomePage cleanly', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MainApp());
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.text('Ý kiến SV - Khoa CNTT'), findsOneWidget);
    expect(find.text('Gửi ý kiến lên Khoa'), findsOneWidget);
    expect(find.text('Đào tạo'), findsOneWidget);
    expect(find.text('Cơ sở vật chất'), findsOneWidget);
  });
}
