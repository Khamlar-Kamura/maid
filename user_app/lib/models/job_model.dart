class JobModel {
  final String id;
  final String customerId;
  final String customerName;
  final String maidId;
  final String? maidName;
  final String service;
  final String serviceType;
  final DateTime scheduledDate;
  final String scheduledTime;
  final double price;
  final JobStatus status;
  final String address;
  final LocationModel? location;
  final String? notes;
  final String? specialRequirements;
  final bool isUrgent;
  final bool paymentCompleted;
  final String paymentMethod;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final JobRating? rating;

  JobModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.maidId,
    this.maidName,
    required this.service,
    required this.serviceType,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.price,
    required this.status,
    required this.address,
    this.location,
    this.notes,
    this.specialRequirements,
    this.isUrgent = false,
    this.paymentCompleted = false,
    required this.paymentMethod,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
    this.rating,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      maidId: json['maid_id']?.toString() ?? '',
      maidName: json['maid_name']?.toString(),
      service: json['service']?.toString() ?? '',
      serviceType: json['service_type']?.toString() ?? '',
      scheduledDate: DateTime.parse(json['scheduled_date']?.toString() ?? DateTime.now().toIso8601String()),
      scheduledTime: json['scheduled_time']?.toString() ?? '',
      price: (json['price'] ?? 0).toDouble(),
      status: JobStatus.fromString(json['status']?.toString() ?? 'pending'),
      address: json['address']?.toString() ?? '',
      location: json['location'] != null ? LocationModel.fromJson(json['location']) : null,
      notes: json['notes']?.toString(),
      specialRequirements: json['special_requirements']?.toString(),
      isUrgent: json['is_urgent'] == true,
      paymentCompleted: json['payment_completed'] == true,
      paymentMethod: json['payment_method']?.toString() ?? '',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()),
      rating: json['rating'] != null ? JobRating.fromJson(json['rating']) : null,
    );
  }

  // เพิ่มเมธอดสำหรับแปลงจาก notification
  factory JobModel.fromNotification(Map<String, dynamic> json) {
    return JobModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      maidId: json['maid_id']?.toString() ?? '',
      maidName: json['maid_name']?.toString(),
      service: json['service']?.toString() ?? '',
      serviceType: json['service_type']?.toString() ?? json['service']?.toString() ?? '',
      scheduledDate: _parseDate(json['scheduled_date'] ?? json['date']),
      scheduledTime: json['scheduled_time']?.toString() ?? json['time']?.toString() ?? '',
      price: (json['price'] ?? 0).toDouble(),
      status: JobStatus.fromString(json['status']?.toString() ?? 'pending'),
      address: json['address']?.toString() ?? '',
      location: json['location'] != null ? LocationModel.fromJson(json['location']) : null,
      notes: json['notes']?.toString(),
      specialRequirements: json['special_requirements']?.toString(),
      isUrgent: json['is_urgent'] == true,
      paymentCompleted: json['payment_completed'] == true,
      paymentMethod: json['payment_method']?.toString() ?? '',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
      updatedAt: _parseDate(json['updatedAt'] ?? json['updated_at']),
      rating: json['rating'] != null ? JobRating.fromJson(json['rating']) : null,
    );
  }

  // เพิ่มเมธอดสำหรับแปลงจาก accepted job
  factory JobModel.fromAcceptedJob(Map<String, dynamic> json) {
    return JobModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      maidId: json['maid_id']?.toString() ?? '',
      maidName: json['maid_name']?.toString(),
      service: json['service']?.toString() ?? '',
      serviceType: json['service_type']?.toString() ?? json['service']?.toString() ?? '',
      scheduledDate: _parseDate(json['scheduled_date'] ?? json['date']),
      scheduledTime: json['scheduled_time']?.toString() ?? json['time']?.toString() ?? '',
      price: (json['price'] ?? 0).toDouble(),
      status: JobStatus.confirmed, // งานที่รับแล้วจะเป็น confirmed
      address: json['address']?.toString() ?? '',
      location: json['location'] != null ? LocationModel.fromJson(json['location']) : null,
      notes: json['notes']?.toString(),
      specialRequirements: json['special_requirements']?.toString(),
      isUrgent: json['is_urgent'] == true,
      paymentCompleted: json['payment_completed'] == true,
      paymentMethod: json['payment_method']?.toString() ?? '',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
      updatedAt: _parseDate(json['updatedAt'] ?? json['updated_at']),
      rating: json['rating'] != null ? JobRating.fromJson(json['rating']) : null,
    );
  }

  // Helper method สำหรับ parse date
  static DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    try {
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      return DateTime.now();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'customer_name': customerName,
      'maid_id': maidId,
      'maid_name': maidName,
      'service': service,
      'service_type': serviceType,
      'scheduled_date': scheduledDate.toIso8601String(),
      'scheduled_time': scheduledTime,
      'price': price,
      'status': status.value,
      'address': address,
      'location': location?.toJson(),
      'notes': notes,
      'special_requirements': specialRequirements,
      'is_urgent': isUrgent,
      'payment_completed': paymentCompleted,
      'payment_method': paymentMethod,
      'completed_at': completedAt?.toIso8601String(),
      'rating': rating?.toJson(),
    };
  }

  // สำหรับแสดงวันที่ในรูปแบบลาว
  String get dateText {
    const months = [
      'ມັງກອນ', 'ກຸມພາ', 'ມີນາ', 'ເມສາ', 'ພຶດສະພາ', 'ມິຖຸນາ',
      'ກໍລະກົດ', 'ສິງຫາ', 'ກັນຍາ', 'ຕຸລາ', 'ພະຈິກ', 'ທັນວາ'
    ];
    return '${scheduledDate.day} ${months[scheduledDate.month - 1]} ${scheduledDate.year}';
  }

  // สำหรับแสดงเวลาในรูปแบบลาว
  String get timeText {
    return scheduledTime;
  }

  // ตรวจสอบว่างานนี้อยู่ในสถานะที่สามารถแก้ไขได้
  bool get canEdit {
    return status == JobStatus.pending || status == JobStatus.confirmed;
  }

  // ตรวจสอบว่างานนี้เสร็จสิ้นแล้ว
  bool get isCompleted {
    return status == JobStatus.completed;
  }

  // ตรวจสอบว่างานนี้ถูกยกเลิก
  bool get isCancelled {
    return status == JobStatus.cancelled;
  }
}

// Location Model
class LocationModel {
  final double lat;
  final double lng;

  LocationModel({
    required this.lat,
    required this.lng,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      lat: (json['lat'] ?? 0).toDouble(),
      lng: (json['lng'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }
}

// Job Status Enum
enum JobStatus {
  pending('ລໍຖ້າຢືນຢັນ'),
  confirmed('ຢືນຢັນແລ້ວ'),
  inProgress('ກຳລັງດຳເນີນການ'),
  completed('ເສັດສິ້ນ'),
  cancelled('ຍົກເລີກ');

  const JobStatus(this.lao);
  final String lao;

  String get value => name;

  static JobStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return JobStatus.pending;
      case 'confirmed':
      case 'accepted':
        return JobStatus.confirmed;
      case 'in_progress':
      case 'inprogress':
        return JobStatus.inProgress;
      case 'completed':
        return JobStatus.completed;
      case 'cancelled':
        return JobStatus.cancelled;
      default:
        return JobStatus.pending;
    }
  }
}

// Job Rating Model
class JobRating {
  final int rating;
  final String? comment;
  final DateTime ratedAt;

  JobRating({
    required this.rating,
    this.comment,
    required this.ratedAt,
  });

  factory JobRating.fromJson(Map<String, dynamic> json) {
    return JobRating(
      rating: json['rating'] ?? 0,
      comment: json['comment']?.toString(),
      ratedAt: DateTime.parse(json['rated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'rated_at': ratedAt.toIso8601String(),
    };
  }
}