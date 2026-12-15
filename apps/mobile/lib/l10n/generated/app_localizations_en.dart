// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Ride';

  @override
  String get appTitleDriver => 'Smart Ride Driver';

  @override
  String get navRide => 'Ride';

  @override
  String get navTrips => 'My trips';

  @override
  String get navAccount => 'Account';

  @override
  String get navRequests => 'Requests';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get navDocuments => 'Documents';

  @override
  String get demoBanner =>
      'Demo build: the data shown is for preview only and is not connected to the service yet.';

  @override
  String get whereTo => 'Where to?';

  @override
  String get whereToSubtitle => 'Set your pickup and destination';

  @override
  String get shortcuts => 'Shortcuts';

  @override
  String get shortcutHome => 'Home';

  @override
  String get shortcutWork => 'Work';

  @override
  String get shortcutEmergency => 'Emergency';

  @override
  String get pricingTitle => 'How the price works';

  @override
  String get pricingFixed =>
      'The fare is fixed and calculated from the approved tariff. You see it before you confirm.';

  @override
  String get pricingNegotiation =>
      'Negotiation and rider offers arrive in the second release.';

  @override
  String get mapYourLocation => 'Your current location on the map';

  @override
  String get mapRoute => 'Ride route on the map';

  @override
  String get mapArea => 'Your area on the map';

  @override
  String get mapPlaceholder =>
      'The map is added once a maps provider is chosen';

  @override
  String get requestTitle => 'Request a ride';

  @override
  String get pickup => 'Pickup';

  @override
  String get destination => 'Destination';

  @override
  String get pickupDemo => 'Current pickup point';

  @override
  String get destinationDemo => 'Demo destination';

  @override
  String get estimatedFare => 'Estimated fare';

  @override
  String distanceAndTime(String km, String minutes) {
    return '$km km, about $minutes min';
  }

  @override
  String get confirmRide => 'Confirm request';

  @override
  String get sending => 'Sending the request...';

  @override
  String get cashNote =>
      'Payment is cash to the driver. Confirming means you accept the shown fare.';

  @override
  String get trackingTitle => 'Track your ride';

  @override
  String get rideStatus => 'Ride status';

  @override
  String get shareRide => 'Share';

  @override
  String get callDriver => 'Call';

  @override
  String get emergency => 'Emergency';

  @override
  String actionNotReady(String action) {
    return '$action will be available once the service is connected.';
  }

  @override
  String get trackingNote =>
      'This screen shows demo data until the rides service is connected.';

  @override
  String get historyTitle => 'My trips';

  @override
  String get historyEmpty =>
      'No trips yet. Request your first ride from the home screen.';

  @override
  String tripSubtitle(String status, String km) {
    return '$status · $km km';
  }

  @override
  String get accountTitle => 'My account';

  @override
  String get demoAccount => 'Demo account';

  @override
  String roleLabel(String role) {
    return 'Role: $role';
  }

  @override
  String get roleRider => 'Rider';

  @override
  String get roleDriver => 'Driver';

  @override
  String get verifyPhone => 'Phone verification';

  @override
  String get verifyPhoneLater => 'Added in the second milestone';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyLater => 'Written before launch';

  @override
  String get supportTitle => 'Support and emergency';

  @override
  String get supportLater => 'Operating numbers are approved before launch';

  @override
  String get versionLabel => 'Demo build 0.1.0';

  @override
  String get language => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get driverRequestsTitle => 'Ride requests';

  @override
  String get online => 'Ready for rides';

  @override
  String get offline => 'Not available';

  @override
  String get onlineSubtitle => 'Nearby rider requests will appear here.';

  @override
  String get offlineSubtitle =>
      'No requests arrive until you turn receiving on.';

  @override
  String get demoRequest => 'Demo request';

  @override
  String distanceLine(String km, String minutes) {
    return '$km km · $minutes min';
  }

  @override
  String get acceptRequest => 'Accept request';

  @override
  String get currentRideTitle => 'Current ride';

  @override
  String get currentStatus => 'Current status';

  @override
  String fareShown(String fare) {
    return 'Shown fare: $fare';
  }

  @override
  String get commissionNote =>
      'The platform commission is calculated from the admin settings.';

  @override
  String get arrivedAtPickup => 'I arrived at the pickup point';

  @override
  String get startRide => 'Start the ride';

  @override
  String get finishRide => 'Finish the ride';

  @override
  String get rideFinished => 'The ride is finished.';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get todayEarnings => 'Today\'s earnings';

  @override
  String get earningsNote =>
      'Earnings appear once the service is connected and the commission is set by the admin.';

  @override
  String get tripLog => 'Trip log';

  @override
  String get tripLogEmpty => 'Empty in the demo build';

  @override
  String get wallet => 'Wallet';

  @override
  String get walletLater => 'Added in the second release';

  @override
  String get documentsTitle => 'My documents';

  @override
  String get docsPending =>
      'Your account is not approved yet. No requests arrive before the documents are reviewed and the account is approved.';

  @override
  String get notUploaded => 'Not uploaded';

  @override
  String get upload => 'Upload';

  @override
  String get uploadLater =>
      'Uploading documents is enabled once the storage service is connected.';

  @override
  String get docLicense => 'Driving license';

  @override
  String get docVehicleLicense => 'Vehicle license';

  @override
  String get docNationalId => 'National ID';

  @override
  String get docVehiclePhotos => 'Vehicle photos, inside and out';

  @override
  String get rideStatus_requested => 'Requested';

  @override
  String get rideStatus_searching => 'Looking for a driver';

  @override
  String get rideStatus_offered => 'Waiting for the driver to accept';

  @override
  String get rideStatus_assigned => 'Driver assigned';

  @override
  String get rideStatus_driverArriving => 'Driver on the way';

  @override
  String get rideStatus_inProgress => 'Ride in progress';

  @override
  String get rideStatus_completed => 'Completed';

  @override
  String get rideStatus_cancelled => 'Cancelled';

  @override
  String get rideStatus_expired => 'Expired';

  @override
  String get rideStatus_noDriverFound => 'No driver found';

  @override
  String get demoDriverName => 'Demo driver';

  @override
  String get searchDestination => 'Search for a place';

  @override
  String get tapMapHint => 'Tap the map to set your destination';

  @override
  String get pickOnMap => 'Pick on the map';

  @override
  String get confirmDestination => 'Confirm destination';

  @override
  String get searching => 'Searching...';

  @override
  String get noPlacesFound => 'No places found';

  @override
  String routeSummary(String km, String minutes) {
    return '$km km · $minutes min';
  }

  @override
  String get mapTokenMissing =>
      'The map is not configured yet. Add the map token to the build.';

  @override
  String get mapUnavailable => 'The map could not be loaded.';

  @override
  String get pickupLabel => 'Pickup';

  @override
  String get routingFailed => 'Could not calculate the route. Try again.';

  @override
  String get recentPlaces => 'Recent';

  @override
  String get noRecentPlaces => 'No recent places yet';

  @override
  String get moveMapHint => 'Move the map to choose a spot';

  @override
  String get useThisAddress => 'Confirm this location';

  @override
  String get searchPlaceHint => 'Type a place or street name';

  @override
  String get fareModeFixed => 'Fixed fare';

  @override
  String get fareModeNegotiate => 'Suggest your fare';

  @override
  String get systemFare => 'System fare';

  @override
  String get yourFare => 'Your fare';

  @override
  String get offerRule => 'The fare cannot be below 60% of the system fare';

  @override
  String get sendOffer => 'Send offer to drivers';

  @override
  String get offerSentDemo =>
      'Your offer is demo only: negotiation goes live once drivers are connected.';

  @override
  String get requestRideCta => 'Request the ride';
}
