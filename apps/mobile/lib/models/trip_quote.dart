/// عرض سعر لرحلة قبل تأكيدها.
class TripQuote {
  const TripQuote({
    required this.distanceKm,
    required this.durationMinutes,
    required this.fareEgp,
    required this.minimumFareEgp,
  });

  final double distanceKm;
  final int durationMinutes;
  final num fareEgp;
  final num minimumFareEgp;
}
