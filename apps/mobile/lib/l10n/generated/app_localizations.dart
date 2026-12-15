import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Ride'**
  String get appTitle;

  /// No description provided for @appTitleDriver.
  ///
  /// In en, this message translates to:
  /// **'Smart Ride Driver'**
  String get appTitleDriver;

  /// No description provided for @navRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get navRide;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'My trips'**
  String get navTrips;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @navDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get navDocuments;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo build: the data shown is for preview only and is not connected to the service yet.'**
  String get demoBanner;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @whereToSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set your pickup and destination'**
  String get whereToSubtitle;

  /// No description provided for @shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcuts;

  /// No description provided for @shortcutHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get shortcutHome;

  /// No description provided for @shortcutWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get shortcutWork;

  /// No description provided for @shortcutEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get shortcutEmergency;

  /// No description provided for @pricingTitle.
  ///
  /// In en, this message translates to:
  /// **'How the price works'**
  String get pricingTitle;

  /// No description provided for @pricingFixed.
  ///
  /// In en, this message translates to:
  /// **'The fare is fixed and calculated from the approved tariff. You see it before you confirm.'**
  String get pricingFixed;

  /// No description provided for @pricingNegotiation.
  ///
  /// In en, this message translates to:
  /// **'Negotiation and rider offers arrive in the second release.'**
  String get pricingNegotiation;

  /// No description provided for @mapYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your current location on the map'**
  String get mapYourLocation;

  /// No description provided for @mapRoute.
  ///
  /// In en, this message translates to:
  /// **'Ride route on the map'**
  String get mapRoute;

  /// No description provided for @mapArea.
  ///
  /// In en, this message translates to:
  /// **'Your area on the map'**
  String get mapArea;

  /// No description provided for @mapPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The map is added once a maps provider is chosen'**
  String get mapPlaceholder;

  /// No description provided for @requestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a ride'**
  String get requestTitle;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @pickupDemo.
  ///
  /// In en, this message translates to:
  /// **'Current pickup point'**
  String get pickupDemo;

  /// No description provided for @destinationDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo destination'**
  String get destinationDemo;

  /// No description provided for @estimatedFare.
  ///
  /// In en, this message translates to:
  /// **'Estimated fare'**
  String get estimatedFare;

  /// No description provided for @distanceAndTime.
  ///
  /// In en, this message translates to:
  /// **'{km} km, about {minutes} min'**
  String distanceAndTime(String km, String minutes);

  /// No description provided for @confirmRide.
  ///
  /// In en, this message translates to:
  /// **'Confirm request'**
  String get confirmRide;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending the request...'**
  String get sending;

  /// No description provided for @cashNote.
  ///
  /// In en, this message translates to:
  /// **'Payment is cash to the driver. Confirming means you accept the shown fare.'**
  String get cashNote;

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your ride'**
  String get trackingTitle;

  /// No description provided for @rideStatus.
  ///
  /// In en, this message translates to:
  /// **'Ride status'**
  String get rideStatus;

  /// No description provided for @shareRide.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareRide;

  /// No description provided for @callDriver.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callDriver;

  /// No description provided for @emergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get emergency;

  /// No description provided for @actionNotReady.
  ///
  /// In en, this message translates to:
  /// **'{action} will be available once the service is connected.'**
  String actionNotReady(String action);

  /// No description provided for @trackingNote.
  ///
  /// In en, this message translates to:
  /// **'This screen shows demo data until the rides service is connected.'**
  String get trackingNote;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'My trips'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips yet. Request your first ride from the home screen.'**
  String get historyEmpty;

  /// No description provided for @tripSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{status} · {km} km'**
  String tripSubtitle(String status, String km);

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get accountTitle;

  /// No description provided for @demoAccount.
  ///
  /// In en, this message translates to:
  /// **'Demo account'**
  String get demoAccount;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String roleLabel(String role);

  /// No description provided for @roleRider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get roleRider;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @verifyPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone verification'**
  String get verifyPhone;

  /// No description provided for @verifyPhoneLater.
  ///
  /// In en, this message translates to:
  /// **'Added in the second milestone'**
  String get verifyPhoneLater;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyLater.
  ///
  /// In en, this message translates to:
  /// **'Written before launch'**
  String get privacyPolicyLater;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support and emergency'**
  String get supportTitle;

  /// No description provided for @supportLater.
  ///
  /// In en, this message translates to:
  /// **'Operating numbers are approved before launch'**
  String get supportLater;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo build 0.1.0'**
  String get versionLabel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @driverRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ride requests'**
  String get driverRequestsTitle;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Ready for rides'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get offline;

  /// No description provided for @onlineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby rider requests will appear here.'**
  String get onlineSubtitle;

  /// No description provided for @offlineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No requests arrive until you turn receiving on.'**
  String get offlineSubtitle;

  /// No description provided for @demoRequest.
  ///
  /// In en, this message translates to:
  /// **'Demo request'**
  String get demoRequest;

  /// No description provided for @distanceLine.
  ///
  /// In en, this message translates to:
  /// **'{km} km · {minutes} min'**
  String distanceLine(String km, String minutes);

  /// No description provided for @acceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept request'**
  String get acceptRequest;

  /// No description provided for @currentRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Current ride'**
  String get currentRideTitle;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get currentStatus;

  /// No description provided for @fareShown.
  ///
  /// In en, this message translates to:
  /// **'Shown fare: {fare}'**
  String fareShown(String fare);

  /// No description provided for @commissionNote.
  ///
  /// In en, this message translates to:
  /// **'The platform commission is calculated from the admin settings.'**
  String get commissionNote;

  /// No description provided for @arrivedAtPickup.
  ///
  /// In en, this message translates to:
  /// **'I arrived at the pickup point'**
  String get arrivedAtPickup;

  /// No description provided for @startRide.
  ///
  /// In en, this message translates to:
  /// **'Start the ride'**
  String get startRide;

  /// No description provided for @finishRide.
  ///
  /// In en, this message translates to:
  /// **'Finish the ride'**
  String get finishRide;

  /// No description provided for @rideFinished.
  ///
  /// In en, this message translates to:
  /// **'The ride is finished.'**
  String get rideFinished;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// No description provided for @todayEarnings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s earnings'**
  String get todayEarnings;

  /// No description provided for @earningsNote.
  ///
  /// In en, this message translates to:
  /// **'Earnings appear once the service is connected and the commission is set by the admin.'**
  String get earningsNote;

  /// No description provided for @tripLog.
  ///
  /// In en, this message translates to:
  /// **'Trip log'**
  String get tripLog;

  /// No description provided for @tripLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty in the demo build'**
  String get tripLogEmpty;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @walletLater.
  ///
  /// In en, this message translates to:
  /// **'Added in the second release'**
  String get walletLater;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'My documents'**
  String get documentsTitle;

  /// No description provided for @docsPending.
  ///
  /// In en, this message translates to:
  /// **'Your account is not approved yet. No requests arrive before the documents are reviewed and the account is approved.'**
  String get docsPending;

  /// No description provided for @notUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded'**
  String get notUploaded;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @uploadLater.
  ///
  /// In en, this message translates to:
  /// **'Uploading documents is enabled once the storage service is connected.'**
  String get uploadLater;

  /// No description provided for @docLicense.
  ///
  /// In en, this message translates to:
  /// **'Driving license'**
  String get docLicense;

  /// No description provided for @docVehicleLicense.
  ///
  /// In en, this message translates to:
  /// **'Vehicle license'**
  String get docVehicleLicense;

  /// No description provided for @docNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get docNationalId;

  /// No description provided for @docVehiclePhotos.
  ///
  /// In en, this message translates to:
  /// **'Vehicle photos, inside and out'**
  String get docVehiclePhotos;

  /// No description provided for @rideStatus_requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get rideStatus_requested;

  /// No description provided for @rideStatus_searching.
  ///
  /// In en, this message translates to:
  /// **'Looking for a driver'**
  String get rideStatus_searching;

  /// No description provided for @rideStatus_offered.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the driver to accept'**
  String get rideStatus_offered;

  /// No description provided for @rideStatus_assigned.
  ///
  /// In en, this message translates to:
  /// **'Driver assigned'**
  String get rideStatus_assigned;

  /// No description provided for @rideStatus_driverArriving.
  ///
  /// In en, this message translates to:
  /// **'Driver on the way'**
  String get rideStatus_driverArriving;

  /// No description provided for @rideStatus_inProgress.
  ///
  /// In en, this message translates to:
  /// **'Ride in progress'**
  String get rideStatus_inProgress;

  /// No description provided for @rideStatus_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get rideStatus_completed;

  /// No description provided for @rideStatus_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get rideStatus_cancelled;

  /// No description provided for @rideStatus_expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get rideStatus_expired;

  /// No description provided for @rideStatus_noDriverFound.
  ///
  /// In en, this message translates to:
  /// **'No driver found'**
  String get rideStatus_noDriverFound;

  /// No description provided for @demoDriverName.
  ///
  /// In en, this message translates to:
  /// **'Demo driver'**
  String get demoDriverName;

  /// No description provided for @searchDestination.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get searchDestination;

  /// No description provided for @tapMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set your destination'**
  String get tapMapHint;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on the map'**
  String get pickOnMap;

  /// No description provided for @confirmDestination.
  ///
  /// In en, this message translates to:
  /// **'Confirm destination'**
  String get confirmDestination;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searching;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get noPlacesFound;

  /// No description provided for @routeSummary.
  ///
  /// In en, this message translates to:
  /// **'{km} km · {minutes} min'**
  String routeSummary(String km, String minutes);

  /// No description provided for @mapTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'The map is not configured yet. Add the map token to the build.'**
  String get mapTokenMissing;

  /// No description provided for @mapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The map could not be loaded.'**
  String get mapUnavailable;

  /// No description provided for @pickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupLabel;

  /// No description provided for @routingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate the route. Try again.'**
  String get routingFailed;

  /// No description provided for @recentPlaces.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentPlaces;

  /// No description provided for @noRecentPlaces.
  ///
  /// In en, this message translates to:
  /// **'No recent places yet'**
  String get noRecentPlaces;

  /// No description provided for @moveMapHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map to choose a spot'**
  String get moveMapHint;

  /// No description provided for @useThisAddress.
  ///
  /// In en, this message translates to:
  /// **'Confirm this location'**
  String get useThisAddress;

  /// No description provided for @searchPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Type a place or street name'**
  String get searchPlaceHint;

  /// No description provided for @fareModeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed fare'**
  String get fareModeFixed;

  /// No description provided for @fareModeNegotiate.
  ///
  /// In en, this message translates to:
  /// **'Suggest your fare'**
  String get fareModeNegotiate;

  /// No description provided for @systemFare.
  ///
  /// In en, this message translates to:
  /// **'System fare'**
  String get systemFare;

  /// No description provided for @yourFare.
  ///
  /// In en, this message translates to:
  /// **'Your fare'**
  String get yourFare;

  /// No description provided for @offerRule.
  ///
  /// In en, this message translates to:
  /// **'The fare cannot be below 60% of the system fare'**
  String get offerRule;

  /// No description provided for @sendOffer.
  ///
  /// In en, this message translates to:
  /// **'Send offer to drivers'**
  String get sendOffer;

  /// No description provided for @offerSentDemo.
  ///
  /// In en, this message translates to:
  /// **'Your offer is demo only: negotiation goes live once drivers are connected.'**
  String get offerSentDemo;

  /// No description provided for @requestRideCta.
  ///
  /// In en, this message translates to:
  /// **'Request the ride'**
  String get requestRideCta;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
