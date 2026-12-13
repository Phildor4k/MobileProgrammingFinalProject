/// Represents a household service category in Uzbekistan (e.g. Elektrika, Santexnika).
class ServiceCategory {
  final String id;
  final String name;
  final String localName;
  final String description;
  final double avgPriceUzs;
  final int estimatedMinutes;
  final String iconName;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.localName,
    required this.description,
    required this.avgPriceUzs,
    required this.estimatedMinutes,
    required this.iconName,
  });
}
