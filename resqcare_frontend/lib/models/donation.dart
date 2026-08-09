class Donation {
  final String id;
  final String donorId;
  final String donorName;
  final String orphanageId;
  final String orphanageName;
  final double amount;
  final String paymentMethod;
  final String transactionId;
  final String status; // 'pending', 'completed', 'failed'
  final String? message;
  final DateTime createdAt;

  Donation({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.orphanageId,
    required this.orphanageName,
    required this.amount,
    required this.paymentMethod,
    required this.transactionId,
    required this.status,
    this.message,
    required this.createdAt,
  });

  factory Donation.fromJson(Map<String, dynamic> json) {
    return Donation(
      id: json['_id'] ?? json['id'] ?? '',
      donorId: json['donorId'] ?? json['donor_id'] ?? '',
      donorName: json['donorName'] ?? json['donor_name'] ?? 'Anonymous',
      orphanageId: json['orphanageId'] ?? json['orphanage_id'] ?? '',
      orphanageName: json['orphanageName'] ?? json['orphanage_name'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? json['payment_method'] ?? 'upi',
      transactionId: json['transactionId'] ?? json['transaction_id'] ?? '',
      status: json['status'] ?? 'pending',
      message: json['message'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donorId': donorId,
      'donorName': donorName,
      'orphanageId': orphanageId,
      'orphanageName': orphanageName,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'status': status,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get formattedAmount {
    return '₹${amount.toStringAsFixed(2)}';
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  Donation copyWith({
    String? id,
    String? donorId,
    String? donorName,
    String? orphanageId,
    String? orphanageName,
    double? amount,
    String? paymentMethod,
    String? transactionId,
    String? status,
    String? message,
    DateTime? createdAt,
  }) {
    return Donation(
      id: id ?? this.id,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      orphanageId: orphanageId ?? this.orphanageId,
      orphanageName: orphanageName ?? this.orphanageName,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      status: status ?? this.status,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}