class Member {
  final String id;
  final int roleId;
  final String? roleName;
  final String? studentCode;
  final String? className;
  final String email;
  final String password;
  final String givenName;
  final String? surname;

  Member({
    required this.id,
    required this.roleId,
    this.roleName,
    this.studentCode,
    this.className,
    required this.email,
    required this.password,
    required this.givenName,
    this.surname,
  });

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id']?.toString() ?? '',
      roleId: (map['roleId'] ?? map['roleID']) as int,
      roleName: map['roleName']?.toString(),
      studentCode: map['studentCode']?.toString(),
      className: map['className']?.toString(),
      email: map['email']?.toString() ?? '',
      password: map['password']?.toString() ?? '',
      givenName: map['givenName']?.toString() ?? '',
      surname: map['surname']?.toString(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'roleID': roleId,
      'studentCode': studentCode,
      'className': className,
      'email': email,
      'password': password,
      'givenName': givenName,
      'surname': surname ?? '',
    };
  }
}
