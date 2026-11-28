import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/savings_goal.dart';
import '../../application/state/auth_provider.dart';
import '../../application/state/dashboard_provider.dart';
import '../theme/note_ledger_theme.dart';
import 'note_chrome.dart';

/// Ruled progress blocks for the active savings goals.
class DashboardGoalsSection extends ConsumerWidget {
  final List<SavingsGoal> goals;

  const DashboardGoalsSection({
    super.key,
    required this.goals,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        for (var i = 0; i < goals.length; i++)
          SavingsGoalProgressCard(
            goal: goals[i],
            strongRule: i == goals.length - 1,
          ),
      ],
    );
  }
}

/// One savings goal drawn as a ruled progress block.
class SavingsGoalProgressCard extends ConsumerWidget {
  final SavingsGoal goal;
  final bool strongRule;

  const SavingsGoalProgressCard({
    super.key,
    required this.goal,
    this.strongRule = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final currencyService = ref.watch(currencyServiceProvider);
    final locale = user?.locale.toString() ?? 'en';

    final progressPercentage = goal.progressPercentage.toDouble();
    final progressValue = (progressPercentage / 100).clamp(0.0, 1.0);

    final formattedCurrent = currencyService.formatAmount(
      amount: goal.currentAmount,
      currency: goal.currency,
      locale: locale,
    );
    final formattedTarget = currencyService.formatAmount(
      amount: goal.targetAmount,
      currency: goal.currency,
      locale: locale,
    );
    final remaining = goal.targetAmount - goal.currentAmount;
    final safeRemaining = remaining < Decimal.zero ? Decimal.zero : remaining;
    final formattedRemaining = currencyService.formatAmount(
      amount: safeRemaining,
      currency: goal.currency,
      locale: locale,
    );
    final formattedZero = currencyService.formatAmount(
      amount: Decimal.zero,
      currency: goal.currency,
      locale: locale,
    );

    final percentLabel = progressPercentage.toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: strongRule ? NoteColors.ink : NoteColors.hair,
            width: strongRule ? 1.5 : 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '$formattedCurrent of $formattedTarget',
                      style: const TextStyle(fontSize: 12, color: NoteColors.ink2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.yMMMd(locale).format(goal.deadline),
                      style: const TextStyle(fontSize: 12, color: NoteColors.ink2),
                    ),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  text: percentLabel,
                  style: NoteType.money.copyWith(
                    fontSize: 34,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: NoteColors.note,
                    letterSpacing: -1,
                  ),
                  children: const [
                    TextSpan(
                      text: '%',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RuledMeter(greenFraction: progressValue, ticks: true),
          MeterLegend(start: formattedZero, end: formattedRemaining),
        ],
      ),
    );
  }
}
