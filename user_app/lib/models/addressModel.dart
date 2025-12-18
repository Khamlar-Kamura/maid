import 'package:latlong2/latlong.dart';

class AddressModel {
  final String name;
  final String placeName;
  final String phone;
  final String details;
  final String note;
  final LatLng location;
  final String userId;

  const AddressModel({
    required this.name,
    required this.placeName,
    required this.phone,
    required this.details,
    required this.note,
    required this.location,
    required this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'placeName': placeName, // ใช้ camelCase ให้ตรง backend
      'phone': phone,
      'details': details,
      'note': note,
      'location': {
        'latitude': location.latitude,
        'longitude': location.longitude,
      },
      'user_id': userId,
    };
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] ?? {};
    return AddressModel(
      name: json['name'] ?? '',
      placeName: json['placeName'] ?? json['place_name'] ?? '',
      phone: json['phone'] ?? '',
      details: json['details'] ?? '',
      note: json['note'] ?? '',
      location: LatLng(
        (loc['latitude'] ?? json['latitude'] ?? 0.0).toDouble(),
        (loc['longitude'] ?? json['longitude'] ?? 0.0).toDouble(),
      ),
      userId: json['user_id'] ?? '',
    );
  }
}