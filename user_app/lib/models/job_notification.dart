// lib/models/job_notification.dart
class JobNotification {
  final String id;
  final String jobId;
  final String? bookingId;
  final String userId;
  final String customerName;
  final String? customerPhone;
  final String service;
  final String? residence;
  final int bedrooms;
  final int bathrooms;
  final List<String> otherRooms;
  final List<String> specialServices;
  final double hours;
  final String date;
  final String time;
  final Map<String, dynamic> address;
  final double price;
  final bool paymentCompleted;
  final DateTime? paymentDate;
  final String priority; // 'normal' or 'urgent'
  final String status; // 'pending', 'accepted', 'declined', 'expired'
  final String? assignedMaid;
  final List<String> notifiedMaids;
  final List<String> declinedBy;
  final DateTime expiresAt;
  final DateTime bookingDate;
  final DateTime createdAt;

  JobNotification({
    required this.id,
    required this.jobId,
    this.bookingId,
    required this.userId,
    required this.customerName,
    this.customerPhone,
    required this.service,
    this.residence,
    required this.bedrooms,
    required this.bathrooms,
    required this.otherRooms,
    required this.specialServices,
    required this.hours,
    required this.date,
    required this.time,
    required this.address,
    required this.price,
    required this.paymentCompleted,
    this.paymentDate,
    required this.priority,
    required this.status,
    this.assignedMaid,
    required this.notifiedMaids,
    required this.declinedBy,
    required this.expiresAt,
    required this.bookingDate,
    required this.createdAt,
  });

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory JobNotification.fromJson(Map<String, dynamic> json) {
    return JobNotification(
      id: json['id'] ?? json['_id'] ?? '',
      jobId: json['jobId'] ?? json['job_id'] ?? '',
      bookingId: json['bookingId'] ?? json['booking_id'],
      userId: json['userId'] ?? json['user_id'] ?? '',
      customerName: json['customerName'] ?? json['customer_name'] ?? '',
      customerPhone: json['customerPhone'] ?? json['customer_phone'],
      service: json['service'] ?? '',
      residence: json['residence'],
      bedrooms: _parseInt(json['bedrooms']),
      bathrooms: _parseInt(json['bathrooms']),
      // ...existing code...
// ...existing code...
 otherRooms: List<String>.from(json['otherRooms'] ?? json['other_rooms'] ?? []),
    specialServices: List<String>.from(json['specialServices'] ?? json['special_services'] ?? []),
// ...existing code...
// ...existing code...
      hours: _parseDouble(json['hours']),
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      address: Map<String, dynamic>.from(json['address'] ?? {}),
      price: _parseDouble(json['price']),
      paymentCompleted: json['paymentCompleted'] ?? json['payment_completed'] ?? false,
      paymentDate: json['paymentDate'] != null 
          ? DateTime.tryParse(json['paymentDate']) 
          : (json['payment_date'] != null ? DateTime.tryParse(json['payment_date']) : null),
      priority: json['priority'] ?? 'normal',
      status: json['status'] ?? 'pending',
      assignedMaid: json['assignedMaid'] ?? json['assigned_maid'],
       notifiedMaids: List<String>.from(json['notifiedMaids'] ?? json['notified_maids'] ?? []),
    declinedBy: List<String>.from(json['declinedBy'] ?? json['declined_by'] ?? []),
      expiresAt: DateTime.tryParse(json['expiresAt'] ?? json['expires_at'] ?? '') ?? DateTime.now(),
      bookingDate: DateTime.tryParse(json['bookingDate'] ?? json['booking_date'] ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  bool get isUrgent => priority == 'urgent';
  bool get isExpired => DateTime.now().isAfter(expiresAt);
  
  String get addressText {
    if (address.isEmpty) return 'ไม่ระบุที่อยู่';
    List<String> parts = [];
    if (address['placeName'] != null) parts.add(address['placeName']);
    if (address['name'] != null) parts.add(address['name']);
    if (address['details'] != null && address['details'].toString().isNotEmpty) {
      parts.add(address['details']);
    }
    return parts.isNotEmpty ? parts.join(', ') : 'ไม่ระบุที่อยู่';
  }
}