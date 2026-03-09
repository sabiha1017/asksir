class User {
  final String id;
  final String fullName;
  final String email;
  final String hallticketNo;
  final String phone;
  final String year;
  final String group;
  final String? photo;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.hallticketNo,
    required this.phone,
    required this.year,
    required this.group,
    this.photo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      hallticketNo: json['hallticket_no'] ?? '',
      phone: json['phone'] ?? '',
      year: json['year'] ?? '',
      group: json['group'] ?? '',
      photo: json['photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'hallticket_no': hallticketNo,
      'phone': phone,
      'year': year,
      'group': group,
      'photo': photo,
    };
  }
}
