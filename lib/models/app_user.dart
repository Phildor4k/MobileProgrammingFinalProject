/// Represents a registered user in HomeServe Uzbekistan.
class AppUser {
  final String id;
  final String fullName;
  final String phone;
  final String district;
  final bool isBusiness;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.district,
    required this.isBusiness,
  });

  AppUser copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? district,
    bool? isBusiness,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      isBusiness: isBusiness ?? this.isBusiness,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'district': district,
      'isBusiness': isBusiness ? 1 : 0,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      phone: map['phone'] as String,
      district: map['district'] as String,
      isBusiness: (map['isBusiness'] == 1 || map['isBusiness'] == true),
    );
  }
}
