class FeedbackReply {
  final int? id;
  final int feedbackId;
  final String memberId;
  final String replyContent;
  final DateTime? replyDate;
  final String? givenName;
  final String? surname;
  final String? roleName;

  FeedbackReply({
    this.id,
    required this.feedbackId,
    required this.memberId,
    required this.replyContent,
    this.replyDate,
    this.givenName,
    this.surname,
    this.roleName,
  });

  String get authorDisplay {
    String full = '${surname ?? ''} ${givenName ?? ''}'.trim();
    if (roleName == 'admin') {
      return '$full (Khoa CNTT)';
    }
    if (roleName == 'lecturer') {
      return '$full (Giảng viên)';
    }
    return full.isEmpty ? memberId : '$full (Sinh viên)';
  }

  factory FeedbackReply.fromMap(Map<String, dynamic> map) {
    return FeedbackReply(
      id: map['id'] as int?,
      feedbackId: map['feedbackId'] as int,
      memberId: map['memberId'].toString(),
      replyContent: map['replyContent'].toString(),
      replyDate: map['replyDate'] != null
          ? DateTime.tryParse(map['replyDate'].toString())
          : null,
      givenName: map['givenName']?.toString(),
      surname: map['surname']?.toString(),
      roleName: map['roleName']?.toString(),
    );
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'feedbackId': feedbackId,
      'memberId': memberId,
      'replyContent': replyContent,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
