/// حالات الرحلة كما وردت في وثيقة نطاق المنتج.
enum RideStatus {
  requested,
  searching,
  offered,
  assigned,
  driverArriving,
  inProgress,
  completed,
  cancelled,
  expired,
  noDriverFound;

  bool get isTerminal =>
      this == completed ||
      this == cancelled ||
      this == expired ||
      this == noDriverFound;

  /// الانتقالات المسموحة بين الحالات.
  static const Map<RideStatus, List<RideStatus>> allowedTransitions = {
    RideStatus.requested: [RideStatus.searching, RideStatus.cancelled],
    RideStatus.searching: [
      RideStatus.offered,
      RideStatus.assigned,
      RideStatus.noDriverFound,
      RideStatus.expired,
      RideStatus.cancelled,
    ],
    RideStatus.offered: [
      RideStatus.assigned,
      RideStatus.expired,
      RideStatus.cancelled,
    ],
    RideStatus.assigned: [RideStatus.driverArriving, RideStatus.cancelled],
    RideStatus.driverArriving: [RideStatus.inProgress, RideStatus.cancelled],
    RideStatus.inProgress: [RideStatus.completed, RideStatus.cancelled],
    RideStatus.completed: [],
    RideStatus.cancelled: [],
    RideStatus.expired: [],
    RideStatus.noDriverFound: [],
  };

  bool canMoveTo(RideStatus next) =>
      (allowedTransitions[this] ?? const <RideStatus>[]).contains(next);

  /// ترتيب الرحلة السليمة لعرضه كخط زمني.
  static const List<RideStatus> happyPath = [
    RideStatus.requested,
    RideStatus.searching,
    RideStatus.assigned,
    RideStatus.driverArriving,
    RideStatus.inProgress,
    RideStatus.completed,
  ];
}
