import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// مستندات السائق وحالة الاعتماد.
class DriverDocumentsScreen extends StatelessWidget {
  const DriverDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final documents = [
      l10n.docLicense,
      l10n.docVehicleLicense,
      l10n.docNationalId,
      l10n.docVehiclePhotos,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.documentsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.hourglass_empty, color: theme.colorScheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.docsPending,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final document in documents)
            Card(
              child: ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(document),
                subtitle: Text(l10n.notUploaded),
                trailing: OutlinedButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.uploadLater)),
                  ),
                  child: Text(l10n.upload),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
