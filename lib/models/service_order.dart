/// Represents a household service request or active/completed order.
class ServiceOrder {
  final String id;
  final String serviceType;
  final String clientName;
  final String clientPhone;
  final String providerId;
  final String providerName;
  final String district;
  final double price;
  final String description;
  final String urgency;
  final String status; // 'Pending', 'Active', or 'Finished'
  final DateTime createdAt;

  const ServiceOrder({
    required this.id,
    required this.serviceType,
    required this.clientName,
    this.clientPhone = '+998 90 000 00 00',
    this.providerId = '',
    this.providerName = 'Unassigned',
    required this.district,
    required this.price,
    this.description = '',
    this.urgency = 'Standard',
    this.status = 'Pending',
    required this.createdAt,
  });

  ServiceOrder copyWith({
    String? id,
    String? serviceType,
    String? clientName,
    String? clientPhone,
    String? providerId,
    String? providerName,
    String? district,
    double? price,
    String? description,
    String? urgency,
    String? status,
    DateTime? createdAt,
  }) {
    return ServiceOrder(
      id: id ?? this.id,
      serviceType: serviceType ?? this.serviceType,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      district: district ?? this.district,
      price: price ?? this.price,
      description: description ?? this.description,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serviceType': serviceType,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'providerId': providerId,
      'providerName': providerName,
      'district': district,
      'price': price,
      'description': description,
      'urgency': urgency,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ServiceOrder.fromMap(Map<String, dynamic> map) {
    return ServiceOrder(
      id: map['id'] as String,
      serviceType: map['serviceType'] as String,
      clientName: map['clientName'] as String,
      clientPhone: (map['clientPhone'] as String?) ?? '+998 90 000 00 00',
      providerId: (map['providerId'] as String?) ?? '',
      providerName: (map['providerName'] as String?) ?? 'Unassigned',
      district: map['district'] as String,
      price: (map['price'] as num).toDouble(),
      description: (map['description'] as String?) ?? '',
      urgency: (map['urgency'] as String?) ?? 'Standard',
      status: (map['status'] as String?) ?? 'Pending',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
