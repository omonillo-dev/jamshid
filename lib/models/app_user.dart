enum UserRole { teacher, student }

class AppUser {
  AppUser({
    required this.id,
    required this.fullName,
    required this.role,
    required this.email,
    required this.phone,
    required this.groupOrClass,
    required this.hasPassword,
  });

  final String id;
  final String fullName;
  final UserRole role;
  final String email;
  final String phone;
  final String groupOrClass;
  final bool hasPassword;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id": id,
      "fullName": fullName,
      "role": role.name,
      "email": email,
      "phone": phone,
      "groupOrClass": groupOrClass,
      "hasPassword": hasPassword,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final String roleValue = (map["role"] as String?) ?? UserRole.student.name;
    return AppUser(
      id: map["id"] as String? ?? "",
      fullName: map["fullName"] as String? ?? "",
      role: roleValue == UserRole.teacher.name ? UserRole.teacher : UserRole.student,
      email: map["email"] as String? ?? "",
      phone: map["phone"] as String? ?? "",
      groupOrClass: map["groupOrClass"] as String? ?? "",
      hasPassword: map["hasPassword"] as bool? ?? false,
    );
  }
}
