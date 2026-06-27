class UserModel {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? profilePhoto;
  final DateTime? createdAt;
  final String role;

  UserModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    this.profilePhoto,
    this.createdAt,
    this.role = 'pelanggan',
  });

  String get name => fullName;
  String get phone => phoneNumber;
  bool get isActive => true;
  String get idAsString => id.toString();
  bool get isPelanggan => role == 'pelanggan';
  bool get isKaryawan => role == 'karyawan';
  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? json['phone'] ?? '',
      email: json['email'],
      profilePhoto: json['profile_photo'],
      role: json['role'] ?? 'pelanggan',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'email': email,
      'profile_photo': profilePhoto,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
