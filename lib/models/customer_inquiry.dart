class CustomerInquiry {
  final String id;
  final String customerName;
  final String customerPhone;
  final String customerCity;
  final String targetConsultantId;
  final String targetConsultantName;
  final String topic;
  final String message;
  final DateTime createdAt;

  const CustomerInquiry({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.customerCity,
    required this.targetConsultantId,
    required this.targetConsultantName,
    required this.topic,
    required this.message,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerCity': customerCity,
      'targetConsultantId': targetConsultantId,
      'targetConsultantName': targetConsultantName,
      'topic': topic,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
