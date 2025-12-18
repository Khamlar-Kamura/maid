class Location {
  final double? lat;
  final double? lng;

  Location({this.lat, this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: json['lat']?.toDouble(),
      lng: json['lng']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }
}

class AvailableTime {
  final String? start;
  final String? end;

  AvailableTime({this.start, this.end});

  factory AvailableTime.fromJson(Map<String, dynamic> json) {
    return AvailableTime(
      start: json['start'],
      end: json['end'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': start,
      'end': end,
    };
  }
}

class Feedback {
  final String customerId;
  final double rating;
  final String comment;
  final DateTime date;

  Feedback({
    required this.customerId,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) {
    return Feedback(
      customerId: json['customer_id'],
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) ?? 0.0 : 0.0,
      comment: json['comment'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
    };
  }
}

enum MaidStatus { 
  available, // ว่าง
  working, // กำลังทำงาน
  onLeave, // ลาพัก
  pendingReview, // รอตรวจสอบ
  suspended // ระงับการใช้งาน
}

extension MaidStatusExtension on MaidStatus {
  String get thai {
    switch (this) {
      case MaidStatus.available:
        return 'ว่าง';
      case MaidStatus.working:
        return 'กำลังทำงาน';
      case MaidStatus.onLeave:
        return 'ลาพัก';
      case MaidStatus.pendingReview:
        return 'รอตรวจสอบ';
      case MaidStatus.suspended:
        return 'ระงับการใช้งาน';
    }
  }

  static MaidStatus fromThai(String thai) {
    switch (thai) {
      case 'ว่าง':
        return MaidStatus.available;
      case 'กำลังทำงาน':
        return MaidStatus.working;
      case 'ลาพัก':
        return MaidStatus.onLeave;
      case 'รอตรวจสอบ':
        return MaidStatus.pendingReview;
      case 'ระงับการใช้งาน':
        return MaidStatus.suspended;
      default:
        return MaidStatus.pendingReview;
    }
  }
}

class MaidModel {
  final String maidId;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? address;
  final Location? location;
  final String? gender;
  final int? age;
  final List<String> skills;
  final int experienceYears;
  final List<String> preferredWorkType;
  final List<String> availableDays;
  final AvailableTime? availableTime;
  final double expectedSalary;
  final String? profileImage;
  final List<String> documents;
  final MaidStatus status;
  final List<Feedback> feedbacks;
  final int reviewCount;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MaidModel({
    required this.maidId,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    this.address,
    this.location,
    this.gender,
    this.age,
    this.skills = const [],
    this.experienceYears = 0,
    this.preferredWorkType = const [],
    this.availableDays = const [],
    this.availableTime,
    this.expectedSalary = 0,
    this.profileImage,
    this.documents = const [],
    this.status = MaidStatus.pendingReview,
    this.feedbacks = const [],
    this.reviewCount = 0,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  double get averageRating {
    if (feedbacks.isEmpty) return 0.0;
    double total = feedbacks.fold(0.0, (sum, feedback) => sum + feedback.rating);
    return total / feedbacks.length;
  }

  bool get isAvailable => status == MaidStatus.available;

  factory MaidModel.fromJson(Map<String, dynamic> json) {
    List<String> parseStringList(dynamic value) {
      if (value == null) return [];
      if (value is List) return List<String>.from(value);
      if (value is String && value.isNotEmpty) {
        return value.split(',').map((e) => e.trim()).toList();
      }
      return [];
    }

    return MaidModel(
      maidId: json['maid_id'],
      fullName: json['full_name'],
      phoneNumber: json['phone_number'],
      email: json['email'],
      address: json['address'],
      location: json['location'] != null ? Location.fromJson(json['location']) : null,
      gender: json['gender'],
      age: json['age'],
      skills: parseStringList(json['skills']),
      experienceYears: json['experience_years'] ?? 0,
      preferredWorkType: parseStringList(json['preferred_work_type']),
      availableDays: parseStringList(json['available_days']),
      availableTime: json['available_time'] != null 
          ? AvailableTime.fromJson(json['available_time']) : null,
      expectedSalary: json['expected_salary'] != null
          ? double.tryParse(json['expected_salary'].toString()) ?? 0.0
          : 0.0,
      profileImage: json['profile_image'],
      documents: parseStringList(json['documents']),
      status: json['status'] != null 
          ? MaidStatusExtension.fromThai(json['status']) 
          : MaidStatus.pendingReview,
      feedbacks: json['feedbacks'] is List
          ? (json['feedbacks'] as List).map((f) => Feedback.fromJson(f)).toList()
          : [],
      reviewCount: json['review_count'] ?? 0,
      note: json['note'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maid_id': maidId,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'email': email,
      'address': address,
      'location': location?.toJson(),
      'gender': gender,
      'age': age,
      'skills': skills,
      'experience_years': experienceYears,
      'preferred_work_type': preferredWorkType,
      'available_days': availableDays,
      'available_time': availableTime?.toJson(),
      'expected_salary': expectedSalary,
      'profile_image': profileImage,
      'documents': documents,
      'status': status.thai,
      'feedbacks': feedbacks.map((f) => f.toJson()).toList(),
      'review_count': reviewCount,
      'note': note,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}