import 'dart:convert';

/// Represents a solo master (Usta) or multi-service company in Uzbekistan.
class ServiceProvider {
  final String id;
  final String brandName;
  final String description;
  final List<String> services;
  final String district;
  final String phone;
  final String workingHours;
  final double basePrice;
  final bool isOnline;
  final double totalProfit;
  final double rating;
  final int reviewCount;

  const ServiceProvider({
    required this.id,
    required this.brandName,
    required this.description,
    required this.services,
    this.district = 'Yunusobod',
    this.phone = '+998 90 123 45 67',
    this.workingHours = '08:00 - 21:00',
    this.basePrice = 120000.0,
    this.isOnline = true,
    this.totalProfit = 0.0,
    this.rating = 4.8,
    this.reviewCount = 12,
  });

  ServiceProvider copyWith({
    String? id,
    String? brandName,
    String? description,
    List<String>? services,
    String? district,
    String? phone,
    String? workingHours,
    double? basePrice,
    bool? isOnline,
    double? totalProfit,
    double? rating,
    int? reviewCount,
  }) {
    return ServiceProvider(
      id: id ?? this.id,
      brandName: brandName ?? this.brandName,
      description: description ?? this.description,
      services: services ?? this.services,
      district: district ?? this.district,
      phone: phone ?? this.phone,
      workingHours: workingHours ?? this.workingHours,
      basePrice: basePrice ?? this.basePrice,
      isOnline: isOnline ?? this.isOnline,
      totalProfit: totalProfit ?? this.totalProfit,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brandName': brandName,
      'description': description,
      'services': jsonEncode(services),
      'district': district,
      'phone': phone,
      'workingHours': workingHours,
      'basePrice': basePrice,
      'isOnline': isOnline ? 1 : 0,
      'totalProfit': totalProfit,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  factory ServiceProvider.fromMap(Map<String, dynamic> map) {
    final rawServices = map['services'];
    final List<String> parsedServices = rawServices is String
        ? List<String>.from(jsonDecode(rawServices) as List)
        : List<String>.from(rawServices as List);

    return ServiceProvider(
      id: map['id'] as String,
      brandName: map['brandName'] as String,
      description: map['description'] as String,
      services: parsedServices,
      district: (map['district'] as String?) ?? 'Yunusobod',
      phone: (map['phone'] as String?) ?? '+998 90 123 45 67',
      workingHours: (map['workingHours'] as String?) ?? '08:00 - 21:00',
      basePrice: (map['basePrice'] as num?)?.toDouble() ?? 120000.0,
      isOnline: map['isOnline'] == 1 || map['isOnline'] == true,
      totalProfit: (map['totalProfit'] as num?)?.toDouble() ?? 0.0,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
    );
  }
}
