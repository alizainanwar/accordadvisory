enum PostCategory {
  clientMilestone('Client Milestone'),
  newUpdate('New Case / Work'),
  taxAlert('FBR / Tax Alert'),
  advisoryTip('Advisory Tip');

  const PostCategory(this.label);
  final String label;

  static PostCategory fromName(String? value) {
    return PostCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PostCategory.newUpdate,
    );
  }
}

class ConsultantPost {
  final String id;
  final String consultantId;
  final String consultantName;
  final String consultantRole;
  final String city;
  final bool isCeo;
  final PostCategory category;
  final String title;
  final String content;
  final int newClientsCount;
  final int likesCount;
  final DateTime createdAt;

  const ConsultantPost({
    required this.id,
    required this.consultantId,
    required this.consultantName,
    required this.consultantRole,
    required this.city,
    required this.isCeo,
    required this.category,
    required this.title,
    required this.content,
    required this.newClientsCount,
    required this.likesCount,
    required this.createdAt,
  });

  ConsultantPost copyWith({
    String? id,
    int? likesCount,
  }) {
    return ConsultantPost(
      id: id ?? this.id,
      consultantId: consultantId,
      consultantName: consultantName,
      consultantRole: consultantRole,
      city: city,
      isCeo: isCeo,
      category: category,
      title: title,
      content: content,
      newClientsCount: newClientsCount,
      likesCount: likesCount ?? this.likesCount,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'consultantId': consultantId,
      'consultantName': consultantName,
      'consultantRole': consultantRole,
      'city': city,
      'isCeo': isCeo,
      'category': category.name,
      'title': title,
      'content': content,
      'newClientsCount': newClientsCount,
      'likesCount': likesCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ConsultantPost.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawDate = map['createdAt'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate != null && rawDate.toString().contains('Timestamp')) {
      // Handle Firestore Timestamp dynamically if returned without importing cloud_firestore here.
      try {
        parsedDate = (rawDate as dynamic).toDate() as DateTime;
      } catch (_) {}
    }

    return ConsultantPost(
      id: (docId ?? map['id'] ?? '') as String,
      consultantId: (map['consultantId'] ?? '') as String,
      consultantName: (map['consultantName'] ?? 'Consultant') as String,
      consultantRole: (map['consultantRole'] ?? 'Tax Advisor') as String,
      city: (map['city'] ?? 'Lahore') as String,
      isCeo: (map['isCeo'] ?? false) as bool,
      category: PostCategory.fromName(map['category'] as String?),
      title: (map['title'] ?? '') as String,
      content: (map['content'] ?? '') as String,
      newClientsCount: (map['newClientsCount'] as num?)?.toInt() ?? 0,
      likesCount: (map['likesCount'] as num?)?.toInt() ?? 0,
      createdAt: parsedDate,
    );
  }
}
