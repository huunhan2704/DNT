import 'package:bcrypt/bcrypt.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DbHelper {
  DbHelper._init();
  static final DbHelper instance = DbHelper._init();
  Database? _database;

  Future<void> _seedMembers(Database db) async {
    String defaultPassword = BCrypt.hashpw('123456', BCrypt.gensalt());

    await db.insert('member', {
      'id': 'admin000000000000000000000000001',
      'roleID': 3,
      'studentCode': 'CB001',
      'className': 'Văn phòng Khoa CNTT',
      'email': 'admin@cntt.edu.vn',
      'password': defaultPassword,
      'surname': 'Ban Chủ Nhiệm',
      'givenName': 'Khoa CNTT',
    });

    await db.insert('member', {
      'id': 'lect0000000000000000000000000002',
      'roleID': 2,
      'studentCode': 'GV012',
      'className': 'Bộ môn Công nghệ phần mềm',
      'email': 'gv@cntt.edu.vn',
      'password': defaultPassword,
      'surname': 'Trần Văn',
      'givenName': 'Minh',
    });

    await db.insert('member', {
      'id': 'stud0000000000000000000000000003',
      'roleID': 1,
      'studentCode': '1250080122',
      'className': '12DHCNPM02',
      'email': 'sv@cntt.edu.vn',
      'password': defaultPassword,
      'surname': 'Nguyễn Văn',
      'givenName': 'An',
    });

    await db.insert('member', {
      'id': 'stud0000000000000000000000000004',
      'roleID': 1,
      'studentCode': '1250080155',
      'className': '12DHCNPM02',
      'email': 'sv2@cntt.edu.vn',
      'password': defaultPassword,
      'surname': 'Lê Thị',
      'givenName': 'Bình',
    });
  }

  Future<void> _seedFeedbacks(Database db) async {
    await db.execute("""
      CREATE TABLE IF NOT EXISTS status (
        id INTEGER NOT NULL PRIMARY KEY,
        name TEXT NOT NULL
      );
    """);

    await db.execute("""
      INSERT OR IGNORE INTO status (id, name) VALUES
      (0, 'Từ chối'),
      (1, 'Chờ tiếp nhận'),
      (2, 'Đã tiếp nhận'),
      (3, 'Đang xử lý'),
      (4, 'Đã phản hồi');
    """);

    await db.execute("""
      CREATE TABLE IF NOT EXISTS feedbackItem (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        memberId TEXT NOT NULL REFERENCES member(id),
        subCategoryId INTEGER NOT NULL REFERENCES subCategory(id),
        statusId INTEGER NOT NULL REFERENCES status(id),
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        location TEXT,
        priority TEXT NOT NULL,
        isAnonymous INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    """);

    await db.execute("""
      INSERT OR REPLACE INTO feedbackItem (id, memberId, subCategoryId, statusId, title, content, location, priority, isAnonymous, createdAt) VALUES
      (1, 'stud0000000000000000000000000003', 4, 4, 'Cấu hình máy phòng thực hành PM02 chạy Android Emulator bị chậm', 'Kính gửi Khoa CNTT, hiện tại một số máy ở dãy B phòng PM02 chỉ có 8GB RAM và chưa bật ảo hóa VT-x trong BIOS nên khi thực hành môn Lập trình đa nền tảng mở máy ảo rất lag. Mong Khoa hỗ trợ kiểm tra và bật VT-x giúp sinh viên ạ.', 'Phòng máy PM02 - Tầng 3', 'Quan trọng', 0, '2026-12-01 08:30:00'),
      (2, 'stud0000000000000000000000000004', 5, 3, 'Mạng Wi-Fi khu vực giảng đường B4 thường xuyên mất kết nối', 'Trong giờ học thực hành Web và truy cập tài liệu học tập trực tuyến, Wi-Fi IT-Student tại tầng 4 khu B thường bị rớt mạng vào ca 2 buổi sáng. Đề xuất Khoa kiến nghị nâng cấp thêm bộ phát sóng.', 'Giảng đường B402', 'Khẩn cấp', 0, '2026-12-02 09:45:00'),
      (3, 'stud0000000000000000000000000003', 2, 4, 'Đề xuất mở thêm lớp học phần Lập trình đa nền tảng học kỳ tới', 'Hiện tại số lượng sinh viên khóa 12 chuyên ngành CNPM đăng ký học phần Lập trình đa nền tảng rất đông, nhiều bạn chưa đăng ký kịp nhóm thực hành. Mong Khoa xem xét mở bổ sung 1 nhóm thực hành.', 'Học phần Lập trình đa nền tảng', 'Quan trọng', 0, '2026-12-03 14:15:00'),
      (4, 'stud0000000000000000000000000004', 8, 2, 'Xin hướng dẫn quy chuẩn trình bày báo cáo Đồ án chuyên ngành CNPM', 'Em muốn hỏi Khoa đã ban hành mẫu template Word/LaTeX mới nhất cho Đồ án chuyên ngành học kỳ này chưa ạ? Nếu có mong Khoa đăng lên bảng thông báo chung để sinh viên thống nhất định dạng.', 'Bộ môn Công nghệ phần mềm', 'Bình thường', 1, '2026-12-04 10:20:00'),
      (5, 'stud0000000000000000000000000003', 9, 1, 'Kiến nghị tổ chức buổi hội thảo định hướng thực tập doanh nghiệp IT', 'Sinh viên năm 3 và năm 4 rất mong Khoa tổ chức thêm buổi gặp gỡ doanh nghiệp phần mềm để tìm hiểu quy trình phỏng vấn Intern Flutter, Backend và QA/QC trước kỳ thực tập.', 'Hội trường Khoa CNTT', 'Bình thường', 0, '2026-12-05 15:00:00'),
      (6, 'stud0000000000000000000000000004', 6, 1, 'Máy chiếu phòng lý thuyết A305 bị mờ và sai màu', 'Khi giảng viên chiếu slide code nền tối tại phòng A305 thì chữ trên màn chiếu rất mờ, các bạn ngồi từ bàn thứ 4 trở xuống khó theo dõi bài giảng. Mong bộ phận kỹ thuật kiểm tra bóng đèn máy chiếu.', 'Phòng lý thuyết A305', 'Quan trọng', 0, '2026-12-05 16:40:00');
    """);

    await db.execute("""
      CREATE TABLE IF NOT EXISTS feedbackReply (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        feedbackId INTEGER NOT NULL REFERENCES feedbackItem(id),
        memberId TEXT NOT NULL REFERENCES member(id),
        replyContent TEXT NOT NULL,
        replyDate TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    """);

    await db.execute("""
      INSERT OR REPLACE INTO feedbackReply (id, feedbackId, memberId, replyContent, replyDate) VALUES
      (1, 1, 'admin000000000000000000000000001', 'Khoa CNTT đã tiếp nhận ý kiến và giao tổ kỹ thuật phòng máy bật VT-x toàn bộ dàn máy PM02, đồng thời cài sẵn Flutter SDK ổn định để phục vụ thực hành.', '2026-12-02 10:00:00'),
      (2, 2, 'admin000000000000000000000000001', 'Văn phòng Khoa đã gửi phiếu đề nghị Trung tâm Quản trị mạng kiểm tra băng thông Access Point tại dãy B4. Dự kiến hoàn tất khắc phục trong tuần này.', '2026-12-03 08:30:00'),
      (3, 3, 'lect0000000000000000000000000002', 'Bộ môn CNPM đã tổng hợp danh sách sinh viên có nguyện vọng và trình Phòng Đào tạo mở thêm nhóm thực hành 04 vào chiều thứ Sáu.', '2026-12-04 11:15:00');
    """);
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute("""
      CREATE TABLE role(
        id INT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      );
    """);

    await db.execute("""
      INSERT INTO role(id, name) VALUES
      (1, 'student'),
      (2, 'lecturer'),
      (3, 'admin');
    """);

    await db.execute("""
      CREATE TABLE member(
        id TEXT NOT NULL PRIMARY KEY,
        roleID INT NOT NULL REFERENCES role(id),
        studentCode TEXT,
        className TEXT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        givenName TEXT NOT NULL,
        surname TEXT NOT NULL
      );
    """);

    await _seedMembers(db);

    await db.execute("""
      CREATE TABLE category(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        icon TEXT NOT NULL
      );
    """);

    await db.execute("""
      INSERT INTO category (id, name, title, description, icon) VALUES
      (1, 'Đào tạo', 'Chương trình đào tạo & Học vụ Khoa CNTT', 'Tiếp nhận ý kiến về lịch học, lịch thi, đăng ký học phần, chuẩn đầu ra và chương trình đào tạo ngành CNTT.', 'training.png'),
      (2, 'Cơ sở vật chất', 'Phòng máy thực hành & Hạ tầng mạng', 'Phản ánh tình trạng máy tính phòng Lab, phần mềm thực hành, mạng Wi-Fi, máy chiếu và thiết bị phòng học.', 'facility.png'),
      (3, 'Giảng dạy & Đồ án', 'Hoạt động giảng dạy, Cố vấn học tập & Đồ án', 'Đóng góp ý kiến về tài liệu môn học, phương pháp hướng dẫn thực hành, đồ án môn học và khóa luận tốt nghiệp.', 'lecturer.png'),
      (4, 'Hoạt động SV', 'Thực tập doanh nghiệp, Học bổng & CLB Học thuật', 'Ý kiến và đề xuất về thực tập doanh nghiệp IT, nghiên cứu khoa học sinh viên, cuộc thi học thuật và Đoàn - Hội.', 'activity.png');
    """);

    await db.execute("""
      CREATE TABLE subCategory(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        categoryId INTEGER NOT NULL REFERENCES category(id),
        name TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL
      );
    """);

    await db.execute("""
      INSERT INTO subCategory (id, categoryId, name, title, description) VALUES
      (1, 1, 'Lịch học - Lịch thi', 'Phản ánh trùng lịch học, lịch thi', 'Ý kiến liên quan đến thời khóa biểu lý thuyết, phòng thực hành và lịch thi kết thúc học phần.'),
      (2, 1, 'Đăng ký học phần', 'Mở lớp và sĩ số nhóm thực hành', 'Đề xuất mở thêm nhóm học phần, xử lý lỗi đăng ký môn học chuyên ngành CNTT.'),
      (3, 1, 'Chương trình đào tạo', 'Góp ý đề cương & môn học', 'Đề xuất cập nhật công nghệ mới trong chương trình đào tạo Khoa CNTT.'),
      (4, 2, 'Phòng máy thực hành', 'Cấu hình PC & Phần mềm Lab', 'Báo hỏng máy tính, chuột, bàn phím, thiếu IDE/SDK tại các phòng máy thực hành của Khoa.'),
      (5, 2, 'Mạng Wi-Fi & Server', 'Kết nối Internet & Hệ thống LMS', 'Phản ánh chất lượng mạng Wi-Fi, máy chủ nộp bài thực hành của Khoa CNTT.'),
      (6, 2, 'Thiết bị phòng học', 'Máy chiếu, âm thanh & điều hòa', 'Báo cáo sự cố máy chiếu, màn chiếu, micro, quạt và điều hòa tại giảng đường.'),
      (7, 3, 'Giảng dạy & Tài liệu', 'Tài liệu học tập & Phương pháp giảng dạy', 'Góp ý về giáo trình, slide bài giảng và hỗ trợ giải đáp thắc mắc môn học.'),
      (8, 3, 'Đồ án & Thực hành', 'Hướng dẫn Đồ án chuyên ngành & Khóa luận', 'Thắc mắc và kiến nghị về quy trình làm đồ án, phân công giảng viên hướng dẫn.'),
      (9, 4, 'Thực tập doanh nghiệp', 'Kết nối doanh nghiệp & Học kỳ doanh nghiệp', 'Ý kiến về giới thiệu nơi thực tập, giấy giới thiệu và đánh giá thực tập tốt nghiệp.'),
      (10, 4, 'CLB IT & Nghiên cứu KH', 'CLB Lập trình, Seminar & Olympic Tin học', 'Đề xuất tổ chức workshop công nghệ, CLB học thuật và đề tài NCKH sinh viên.');
    """);

    await _seedFeedbacks(db);
  }

  Future<void> _upgradeDb(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _seedFeedbacks(db);
    }
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'it_feedback_cntt.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDb,
      onUpgrade: _upgradeDb,
    );
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }
}
