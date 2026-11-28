import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:personal_finance_tracker/gen_l10n/app_localizations.dart';
import '../../application/state/auth_provider.dart';
import '../../application/state/dashboard_provider.dart';
import '../../domain/value_objects/currency.dart';
import '../theme/note_ledger_theme.dart';
import 'note_chrome.dart';

/// Folded note showing the total balance from the dashboard.
class DashboardBalanceCard extends ConsumerWidget {
  final Decimal balance;

  const DashboardBalanceCard({
    super.key,
    required this.balance,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final currencyService = ref.watch(currencyServiceProvider);
    final currency = user?.baseCurrency ??
        const Currency(
          code: 'USD',
          symbol: '\$',
          name: 'US Dollar',
          decimalPlaces: 2,
        );

    final formattedBalance = currencyService.formatAmount(
      amount: balance,
      currency: currency,
      locale: user?.locale.toString() ?? 'en',
    );

    return NotePanel(
      watermark: currency.symbol,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.totalBalance ?? 'Total Balance',
            style: NoteType.micro,
          ),
          const SizedBox(height: 6),
          Text(
            formattedBalance,
            style: NoteType.money.copyWith(
              fontSize: 40,
              height: 1,
              letterSpacing: -1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: NoteColors.hair)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat.jm().format(DateTime.now()),
                    style: NoteType.micro,
                  ),
                ),
                Text(
                  currency.code,
                  style: NoteType.money.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: NoteColors.ink2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
