class Consultant {
  final String id;
  final String name;
  final String role;
  final bool isCeo;
  final String city;
  final String phone;
  final String whatsapp;
  final String email;
  final String bio;
  final List<String> specialties;
  final int totalClients;
  final int experienceYears;

  const Consultant({
    required this.id,
    required this.name,
    required this.role,
    required this.isCeo,
    required this.city,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.bio,
    required this.specialties,
    required this.totalClients,
    required this.experienceYears,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'AA';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Consultant copyWith({
    String? id,
    String? name,
    String? role,
    bool? isCeo,
    String? city,
    String? phone,
    String? whatsapp,
    String? email,
    String? bio,
    List<String>? specialties,
    int? totalClients,
    int? experienceYears,
  }) {
    return Consultant(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      isCeo: isCeo ?? this.isCeo,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      specialties: specialties ?? this.specialties,
      totalClients: totalClients ?? this.totalClients,
      experienceYears: experienceYears ?? this.experienceYears,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'isCeo': isCeo,
      'city': city,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'bio': bio,
      'specialties': specialties,
      'totalClients': totalClients,
      'experienceYears': experienceYears,
    };
  }

  factory Consultant.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Consultant(
      id: (docId ?? map['id'] ?? '') as String,
      name: (map['name'] ?? 'Consultant') as String,
      role: (map['role'] ?? 'Tax Consultant') as String,
      isCeo: (map['isCeo'] ?? false) as bool,
      city: (map['city'] ?? 'Lahore') as String,
      phone: (map['phone'] ?? '') as String,
      whatsapp: (map['whatsapp'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      bio: (map['bio'] ?? '') as String,
      specialties: List<String>.from(map['specialties'] ?? const []),
      totalClients: (map['totalClients'] as num?)?.toInt() ?? 0,
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 1,
    );
  }
}
