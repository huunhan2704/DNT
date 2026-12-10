class FeedbackItem {
  final int? id;
  final String memberId;
  final int subCategoryId;
  final int statusId;
  final String title;
  final String content;
  final String? location;
  final String priority;
  final int isAnonymous;
  final DateTime? createdAt;

  final String? subCategoryName;
  final String? categoryName;
  final String? categoryIcon;
  final String? statusName;
  final String? givenName;
  final String? surname;
  final String? studentCode;
  final String? className;
  final int replyCount;
  final String? latestReply;

  FeedbackItem({
    this.id,
    required this.memberId,
    required this.subCategoryId,
    required this.statusId,
    required this.title,
    required this.content,
    this.location,
    required this.priority,
    this.isAnonymous = 0,
    this.createdAt,
    this.subCategoryName,
    this.categoryName,
    this.categoryIcon,
    this.statusName,
    this.givenName,
    this.surname,
    this.studentCode,
    this.className,
    this.replyCount = 0,
    this.latestReply,
  });

  String get senderDisplay {
    if (isAnonymous == 1) {
      return 'Sinh viên ẩn danh';
    }
    String full = '${surname ?? ''} ${givenName ?? ''}'.trim();
    if (studentCode != null && studentCode!.isNotEmpty) {
      return '$full ($studentCode)';
    }
    return full.isEmpty ? memberId : full;
  }

  factory FeedbackItem.fromMap(Map<String, dynamic> map) {
    return FeedbackItem(
      id: map['id'] as int?,
      memberId: map['memberId'].toString(),
      subCategoryId: map['subCategoryId'] as int,
      statusId: map['statusId'] as int,
      title: map['title'].toString(),
      content: map['content'].toString(),
      location: map['location']?.toString(),
      priority: map['priority']?.toString() ?? 'Bình thường',
      isAnonymous: (map['isAnonymous'] as int?) ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      subCategoryName: map['subCategoryName']?.toString(),
      categoryName: map['categoryName']?.toString(),
      categoryIcon: map['categoryIcon']?.toString(),
      statusName: map['statusName']?.toString(),
      givenName: map['givenName']?.toString(),
      surname: map['surname']?.toString(),
      studentCode: map['studentCode']?.toString(),
      className: map['className']?.toString(),
      replyCount: map['replyCount'] != null
          ? (map['replyCount'] as num).toInt()
          : 0,
      latestReply: map['latestReply']?.toString(),
    );
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'memberId': memberId,
      'subCategoryId': subCategoryId,
      'statusId': statusId,
      'title': title,
      'content': content,
      'location': location,
      'priority': priority,
      'isAnonymous': isAnonymous,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
