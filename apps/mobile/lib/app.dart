import 'package:flutter/material.dart';

import 'core/app_config.dart';
import 'core/locale_controller.dart';
import 'core/theme.dart';
import 'features/driver/driver_shell.dart';
import 'features/rider/rider_shell.dart';
import 'l10n/generated/app_localizations.dart';

/// جذر التطبيق. نفس الكود يخدم الراكب والسائق، والدور يحدد الشاشات.
class SmartRideApp extends StatefulWidget {
  const SmartRideApp({super.key, required this.role});

  final AppRole role;

  @override
  State<SmartRideApp> createState() => _SmartRideAppState();
}

class _SmartRideAppState extends State<SmartRideApp> {
  @override
  void initState() {
    super.initState();
    localeController.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          locale: localeController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildAppTheme(),
          home: widget.role == AppRole.rider
              ? const RiderShell()
              : const DriverShell(),
        );
      },
    );
  }
}
