class Plant {
  final String id;
  final String name;
  final String species;
  final DateTime addedAt;
  final String notes;
  final String photoUrl;
  final String watering;
  final String light;
  final String temperature;
  final String humidity;

  const Plant({
    required this.id,
    required this.name,
    required this.species,
    required this.addedAt,
    this.notes = '',
    this.photoUrl = '',
    this.watering = 'Раз на тиждень',
    this.light = 'Розсіяне світло',
    this.temperature = '18–25 °C',
    this.humidity = 'Помірна',
  });

  Plant copyWith({
    String? name,
    String? species,
    DateTime? addedAt,
    String? notes,
    String? photoUrl,
    String? watering,
    String? light,
    String? temperature,
    String? humidity,
  }) => Plant(
    id: id,
    name: name ?? this.name,
    species: species ?? this.species,
    addedAt: addedAt ?? this.addedAt,
    notes: notes ?? this.notes,
    photoUrl: photoUrl ?? this.photoUrl,
    watering: watering ?? this.watering,
    light: light ?? this.light,
    temperature: temperature ?? this.temperature,
    humidity: humidity ?? this.humidity,
  );
}
