class Pharmacy {
  final String name;
  final String latitude;
  final String longitude;

  Pharmacy({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory Pharmacy.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'];
    return Pharmacy(
      name: fields['pharmacie'] ?? 'Pharmacie inconnue',
      latitude: fields['latitude'],
      longitude: fields['longitude'],
    );
  }
}
