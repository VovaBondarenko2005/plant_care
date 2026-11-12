class CareEntry {
  final String id;
  final String plantId;
  final String type;
  final DateTime performedAt;
  final String notes;

  const CareEntry({
    required this.id,
    required this.plantId,
    required this.type,
    required this.performedAt,
    this.notes = '',
  });

  CareEntry copyWith({
    String? plantId,
    String? type,
    DateTime? performedAt,
    String? notes,
  }) => CareEntry(
    id: id,
    plantId: plantId ?? this.plantId,
    type: type ?? this.type,
    performedAt: performedAt ?? this.performedAt,
    notes: notes ?? this.notes,
  );
}
