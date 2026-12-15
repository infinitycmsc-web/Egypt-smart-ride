import '../l10n/generated/app_localizations.dart';
import '../models/ride_status.dart';

/// اسم الحالة المعروض للمستخدم بلغة الواجهة الحالية.
String rideStatusLabel(AppLocalizations l10n, RideStatus status) {
  switch (status) {
    case RideStatus.requested:
      return l10n.rideStatus_requested;
    case RideStatus.searching:
      return l10n.rideStatus_searching;
    case RideStatus.offered:
      return l10n.rideStatus_offered;
    case RideStatus.assigned:
      return l10n.rideStatus_assigned;
    case RideStatus.driverArriving:
      return l10n.rideStatus_driverArriving;
    case RideStatus.inProgress:
      return l10n.rideStatus_inProgress;
    case RideStatus.completed:
      return l10n.rideStatus_completed;
    case RideStatus.cancelled:
      return l10n.rideStatus_cancelled;
    case RideStatus.expired:
      return l10n.rideStatus_expired;
    case RideStatus.noDriverFound:
      return l10n.rideStatus_noDriverFound;
  }
}
