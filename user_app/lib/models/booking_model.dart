import 'dart:convert';
class Booking {
  final String id;              // internal id (booking_id หรือ id)
  final String userId;
  final String service;
  final String residence;
  final int bedrooms;
  final int bathrooms;
  final List<String> otherRooms;
  final List<String> specialServices;
  final double hours;
  final String date;            // yyyy-MM-dd
  final String time;            // HH:mm[:ss]
  final Map<String, dynamic> address;
  final int price;              // กีบ (ปัดเป็น int)
  final String status;
  final DateTime bookingDate;
  final DateTime? paymentDate;
  final String expiresAt;

  Booking({
    required this.id,
    required this.userId,
    required this.service,
    required this.residence,
    required this.bedrooms,
    required this.bathrooms,
    required this.otherRooms,
    required this.specialServices,
    required this.hours,
    required this.date,
    required this.time,
    required this.address,
    required this.price,
    required this.status,
    required this.bookingDate,
    this.paymentDate,
    required this.expiresAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    // ---- Price parsing ----
    final dynamic rawPrice = json['total_price'] ?? json['price'] ?? 0;
    int parsedPrice;
    if (rawPrice is int) {
      parsedPrice = rawPrice;
    } else if (rawPrice is double) {
      parsedPrice = rawPrice.round();
    } else if (rawPrice is String) {
      final cleaned = rawPrice.replaceAll(',', '').trim();
      parsedPrice = (double.tryParse(cleaned) ?? 0.0).round();
    } else {
      parsedPrice = 0;
    }

    // ---- Hours parsing (string "3.50" → 3.5) ----
    final dynamic rawHours = json['hours'];
    double parsedHours;
    if (rawHours is int) {
      parsedHours = rawHours.toDouble();
    } else if (rawHours is double) {
      parsedHours = rawHours;
    } else if (rawHours is String) {
      parsedHours = double.tryParse(rawHours.trim()) ?? 0.0;
    } else {
      parsedHours = 0.0;
    }

    // ---- Rooms list parsing ----
    List<String> stringList(dynamic v) {
      if (v is List) {
        return v.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return Booking(
      id: json['booking_id']?.toString()
          ?? json['id']?.toString()
          ?? json['_id']?.toString()
          ?? '',
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      service: json['service_type']?.toString()
          ?? json['service']?.toString()
          ?? '',
      residence: json['residence']?.toString() ?? '',
      bedrooms: _toInt(json['bedrooms']),
      bathrooms: _toInt(json['bathrooms']),
      otherRooms: stringList(json['other_rooms'] ?? json['otherRooms']),
      specialServices: stringList(json['special_services'] ?? json['specialServices']),
      hours: parsedHours,
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      address: json['address'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['address'])
          : <String, dynamic>{},
      price: parsedPrice,
      status: json['status']?.toString() ?? '',
      bookingDate: DateTime.tryParse(
              json['booking_date']?.toString() ??
              json['createdAt']?.toString() ??
              '') ??
          DateTime.now(),
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'].toString())
          : null,
      expiresAt: json['expires_at']?.toString() ??
          DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
    );
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is String) {
      return int.tryParse(v) ?? double.tryParse(v)?.round() ?? 0;
    }
    return 0;
  }

  Map<String, dynamic> toJson() => {
        'booking_id': id,
        'user_id': userId,
        'service': service,
        'residence': residence,
        'bedrooms': bedrooms,
        'bathrooms': bathrooms,
        'otherRooms': otherRooms,
        'specialServices': specialServices,
        'hours': hours,
        'date': date,
        'time': time,
        'address': address,
        'price': price,
        'status': status,
        'booking_date': bookingDate.toIso8601String(),
        if (paymentDate != null) 'payment_date': paymentDate!.toIso8601String(),
        'expires_at': expiresAt,
      };

  static List<Booking> listFromJson(String body) {
    final decoded = body.isEmpty ? [] : (body.startsWith('[')
        ? (jsonDecode(body) as List)
        : <dynamic>[]);
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Booking.fromJson)
        .toList();
  }
}