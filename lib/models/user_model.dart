class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? avatar;
  final String? phone;
  final DateTime? createdAt;
  final bool isActive;

  UserModel({required this.id, required this.name, required this.email, required this.role, this.avatar, this.phone, this.createdAt, this.isActive = true});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'student',
      avatar: json['avatar'],
      phone: json['phone'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email, 'role': role,
    'avatar': avatar, 'phone': phone, 'createdAt': createdAt?.toIso8601String(), 'isActive': isActive,
  };

  UserModel copyWith({String? id, String? name, String? email, String? role, String? avatar, String? phone, DateTime? createdAt, bool? isActive}) {
    return UserModel(
      id: id ?? this.id, name: name ?? this.name, email: email ?? this.email,
      role: role ?? this.role, avatar: avatar ?? this.avatar, phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt, isActive: isActive ?? this.isActive,
    );
  }
}
