// ...existing code...
enum UserRole { user, maid }

UserRole _parseRole(dynamic value) {
  switch (value) {
    case 'maid':
    case 'MAID':
      return UserRole.maid;
    case 'user':
    case 'USER':
    default:
      return UserRole.user;
  }
}
// ...existing code...
class User {
  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profileImage;
  final List<Address> addresses;
  final DateTime createdAt;
  final UserRole role;        // เพิ่ม
  final bool isActive;        // เพิ่ม
  final String? maidId;       // เพิ่ม (กรณีเป็นแม่บ้าน)
  // ...existing code...
  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profileImage,
    required this.addresses,
    required this.createdAt,
    required this.role,
    this.isActive = true,
    this.maidId,
  });
  // ...existing code...
  factory User.fromJson(Map<String, dynamic> json) {
    var addressList = (json['addresses'] as List<dynamic>?)
            ?.map((item) => Address.fromJson(item))
            .toList() ??
        [];

    return User(
      id: json['_id'] ?? json['id'] ?? '',
      fullName: json['name'] ?? 'ผู้ใช้ไม่มีชื่อ',
      email: json['email'] ?? '',
      phoneNumber: json['phone'] ?? '',
      profileImage: json['profile_image'],
      addresses: addressList,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      role: _parseRole(json['role']),
      isActive: json['is_active'] ?? json['active'] ?? true,
      maidId: json['maid_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': fullName,
      'email': email,
      'phone': phoneNumber,
      'profile_image': profileImage,
      'addresses': addresses.map((a) => a.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'role': role.name,
      'is_active': isActive,
      if (maidId != null) 'maid_id': maidId,
    };
  }

  bool get isMaid => role == UserRole.maid;
  bool get isUser => role == UserRole.user;
}
// ...existing code...
class Address {
  final String label;
  final String fullAddress;
  final Location? location;
  final String? note;

  Address({
    required this.label,
    required this.fullAddress,
    this.location,
    this.note,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      label: json['label'] ?? '',
      fullAddress: json['full_address'] ?? '',
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : null,
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'full_address': fullAddress,
      'location': location?.toJson(),
      'note': note,
    };
  }
}
// ...existing code...
class Location {
  final double? lat;
  final double? lng;

  Location({this.lat, this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
      };
}
// ...existing code...