import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/money.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/trip_quote.dart';

/// لوحة التفاوض: يعرض السعر المقترح من النظام ويسمح بتعديله ضمن الحد
/// الأدنى المسموح. التفاوض نفسه غير موصول بالسائقين بعد.
class NegotiationSheet extends StatefulWidget {
  const NegotiationSheet({super.key, required this.quote});

  final TripQuote quote;

  @override
  State<NegotiationSheet> createState() => _NegotiationSheetState();
}

class _NegotiationSheetState extends State<NegotiationSheet> {
  late num _offer = widget.quote.fareEgp;

  num get _minimum => widget.quote.fareEgp * 0.6;

  void _step(num delta) {
    final next = _offer + delta;
    if (next < _minimum) {
      return;
    }
    setState(() => _offer = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            l10n.fareModeNegotiate,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.systemFare,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          Text(
            Money.formatEgp(widget.quote.fareEgp),
            textAlign: TextAlign.center,
            style: AppType.fare.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.yourFare,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: _offer - 5 < _minimum ? null : () => _step(-5),
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 16),
              Text(
                Money.formatEgp(_offer),
                style: AppType.fare.copyWith(color: AppColors.navy),
              ),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                onPressed: () => _step(5),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
            ),
            child: Column(
              children: [
                Text(
                  l10n.offerRule,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'التفاوض لسه مش موصول بسائقين حقيقيين، العرض ده تجريبي.',
                  textAlign: TextAlign.center,
                  style: AppType.caption.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.offerSentDemo)),
              );
              Navigator.of(context).pop();
            },
            child: Text(l10n.sendOffer),
          ),
        ],
      ),
    );
  }
}
