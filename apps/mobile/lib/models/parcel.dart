/// تفاصيل الطرد: نوعه وحجمه ومستلمه وملاحظات للسائق.
enum ParcelKind { documents, bag, box, device }

extension ParcelKindLabel on ParcelKind {
  String label(String languageCode) {
    final ar = languageCode == 'ar';
    switch (this) {
      case ParcelKind.documents:
        return ar ? 'مستندات' : 'Documents';
      case ParcelKind.bag:
        return ar ? 'شنطة' : 'Bag';
      case ParcelKind.box:
        return ar ? 'كرتونة' : 'Box';
      case ParcelKind.device:
        return ar ? 'أجهزة' : 'Device';
    }
  }

  static ParcelKind fromName(String? name) => ParcelKind.values.firstWhere(
        (kind) => kind.name == name,
        orElse: () => ParcelKind.box,
      );
}

enum ParcelSize { small, medium, large }

extension ParcelSizeLabel on ParcelSize {
  String label(String languageCode) {
    final ar = languageCode == 'ar';
    switch (this) {
      case ParcelSize.small:
        return ar ? 'صغير (لحد ٢ كجم)' : 'Small (up to 2 kg)';
      case ParcelSize.medium:
        return ar ? 'متوسط (لحد ٨ كجم)' : 'Medium (up to 8 kg)';
      case ParcelSize.large:
        return ar ? 'كبير (لحد ٢٠ كجم)' : 'Large (up to 20 kg)';
    }
  }

  static ParcelSize fromName(String? name) => ParcelSize.values.firstWhere(
        (size) => size.name == name,
        orElse: () => ParcelSize.small,
      );
}

class ParcelDetails {
  const ParcelDetails({
    required this.kind,
    required this.size,
    required this.recipientName,
    required this.recipientPhone,
    this.notes = '',
  });

  final ParcelKind kind;
  final ParcelSize size;
  final String recipientName;
  final String recipientPhone;
  final String notes;

  Map<String, dynamic> toMap() => {
        'kind': kind.name,
        'size': size.name,
        'recipientName': recipientName,
        'recipientPhone': recipientPhone,
        'notes': notes,
      };

  static ParcelDetails? fromMap(Object? value) {
    if (value is! Map) return null;
    return ParcelDetails(
      kind: ParcelKindLabel.fromName(value['kind'] as String?),
      size: ParcelSizeLabel.fromName(value['size'] as String?),
      recipientName: (value['recipientName'] as String?) ?? '',
      recipientPhone: (value['recipientPhone'] as String?) ?? '',
      notes: (value['notes'] as String?) ?? '',
    );
  }
}
