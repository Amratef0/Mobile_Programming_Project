class Member {
  final int? id;
  final String name;
  final String phone;

  Member({this.id, required this.name, required this.phone});

  factory Member.fromMap(Map<String, Object?> map) {
    return Member(
      id: map['id'] as int,
      name: map['name'] as String,
      phone: map['phone'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {'name': name, 'phone': phone};
  }
}
