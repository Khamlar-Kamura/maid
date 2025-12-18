class EarningsModel {
  final String id;
  final String maidId;
  final String jobId;
  final double amount;
  final DateTime dateEarned;
  final bool isPaid;
  final String? paymentMethod;
  final DateTime? paidAt;

  EarningsModel({
    required this.id,
    required this.maidId,
    required this.jobId,
    required this.amount,
    required this.dateEarned,
    required this.isPaid,
    this.paymentMethod,
    this.paidAt,
  });

  factory EarningsModel.fromJson(Map<String, dynamic> json) {
    return EarningsModel(
      id: json['id'],
      maidId: json['maidId'],
      jobId: json['jobId'],
      amount: json['amount'].toDouble(),
      dateEarned: DateTime.parse(json['dateEarned']),
      isPaid: json['isPaid'],
      paymentMethod: json['paymentMethod'],
      paidAt: json['paidAt'] != null 
          ? DateTime.parse(json['paidAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'maidId': maidId,
      'jobId': jobId,
      'amount': amount,
      'dateEarned': dateEarned.toIso8601String(),
      'isPaid': isPaid,
      'paymentMethod': paymentMethod,
      'paidAt': paidAt?.toIso8601String(),
    };
  }
}

class EarningsSummary {
  final double totalEarnings;
  final double paidEarnings;
  final double pendingEarnings;
  final int totalJobs;
  final int completedJobs;
  final double averageRating;

  EarningsSummary({
    required this.totalEarnings,
    required this.paidEarnings,
    required this.pendingEarnings,
    required this.totalJobs,
    required this.completedJobs,
    required this.averageRating,
  });

  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    return EarningsSummary(
      totalEarnings: json['totalEarnings'].toDouble(),
      paidEarnings: json['paidEarnings'].toDouble(),
      pendingEarnings: json['pendingEarnings'].toDouble(),
      totalJobs: json['totalJobs'],
      completedJobs: json['completedJobs'],
      averageRating: json['averageRating'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalEarnings': totalEarnings,
      'paidEarnings': paidEarnings,
      'pendingEarnings': pendingEarnings,
      'totalJobs': totalJobs,
      'completedJobs': completedJobs,
      'averageRating': averageRating,
    };
  }
}
