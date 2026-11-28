import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance_tracker/gen_l10n/app_localizations.dart';
import '../../application/state/dashboard_provider.dart';
import '../../application/state/auth_provider.dart';
import '../../application/state/budget_provider.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/category.dart';
import '../../domain/value_objects/currency.dart';
import '../navigation/app_routes.dart';
import '../theme/note_ledger_theme.dart';
import '../widgets/dashboard_balance_card.dart';
import '../widgets/dashboard_spending_chart.dart';
import '../widgets/dashboard_goals_section.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/note_chrome.dart';
import 'add_edit_transaction_screen.dart';
import 'transaction_list_screen.dart';

/// Dashboard laid out as a currency-paper ledger.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dashboardAsync = ref.watch(dashboardDataProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.dashboard ?? 'Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TransactionListScreen(),
                ),
              );
            },
            tooltip: l10n?.transactions ?? 'Transactions',
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const DashboardLoadingState(),
        error: (error, stack) => DashboardErrorState(error: error.toString()),
        data: (dashboardData) {
          if (!dashboardData.hasTransactions) {
            return const DashboardEmptyState();
          }

          final name = user?.displayName.trim() ?? '';
          final initials = _initials(name.isEmpty ? (user?.email ?? '') : name);

          return RefreshIndicator(
            color: NoteColors.note,
            onRefresh: () async {
              ref.invalidate(dashboardDataProvider);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.appTitle ?? 'Personal Finance Tracker',
                            style: NoteType.micro,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            name.isEmpty ? (l10n?.dashboard ?? 'Dashboard') : name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: NoteColors.paperLo,
                        shape: BoxShape.circle,
                        border: Border.all(color: NoteColors.hairStrong),
                      ),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: NoteColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DashboardBalanceCard(balance: dashboardData.balance),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddEditTransactionScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: Text(l10n?.addTransaction ?? 'Add Transaction'),
                ),
                if (dashboardData.spendingBreakdown.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  LedgerHeading(
                    title: l10n?.monthlySpending ?? 'Monthly Spending',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TransactionListScreen(),
                        ),
                      );
                    },
                  ),
                  _SpendingLedger(dashboardData: dashboardData),
                  DashboardSpendingChart(
                    spendingBreakdown: dashboardData.spendingBreakdown,
                    categories: dashboardData.categories,
                  ),
                ],
                const SizedBox(height: 24),
                LedgerHeading(
                  title: l10n?.budgets ?? 'Budgets',
                  onAction: () {
                    Navigator.pushNamed(context, AppRoutes.budgets);
                  },
                ),
                const _DashboardBudgets(),
                if (dashboardData.activeGoals.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  LedgerHeading(
                    title: l10n?.savingsGoals ?? 'Savings Goals',
                    onAction: () {
                      Navigator.pushNamed(context, AppRoutes.savingsGoals);
                    },
                  ),
                  DashboardGoalsSection(goals: dashboardData.activeGoals),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return parts.isEmpty ? '?' : parts;
  }
}

class _SpendingLedger extends ConsumerWidget {
  final DashboardData dashboardData;

  const _SpendingLedger({required this.dashboardData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final currencyService = ref.watch(currencyServiceProvider);
    final currency = user?.baseCurrency ??
        const Currency(
          code: 'USD',
          symbol: '\$',
          name: 'US Dollar',
          decimalPlaces: 2,
        );
    final entries = dashboardData.spendingBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          LedgerRow(
            strongRule: i == entries.length - 1,
            mark: SizedBox(
              width: 28,
              child: Text(
                dashboardData.categories[entries[i].key]?.icon ?? '·',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: NoteColors.note),
              ),
            ),
            title: dashboardData.categories[entries[i].key]?.name ?? 'Unknown',
            amount: currencyService.formatAmount(
              amount: entries[i].value,
              currency: currency,
              locale: user?.locale.toString() ?? 'en',
            ),
          ),
      ],
    );
  }
}

class _DashboardBudgets extends ConsumerWidget {
  const _DashboardBudgets();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final budgetTracker = ref.watch(budgetTrackerProvider);
    final categories = ref.watch(dashboardDataProvider).value?.categories ?? {};

    if (user == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<List<Budget>>(
      future: budgetTracker.getAll(user.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: LinearProgressIndicator(minHeight: 2),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Error loading budgets: ${snapshot.error}',
              style: const TextStyle(fontSize: 12, color: NoteColors.over),
            ),
          );
        }
        final budgets = snapshot.data ?? [];
        if (budgets.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No budgets yet',
              style: TextStyle(fontSize: 12, color: NoteColors.ink2),
            ),
          );
        }
        final overCount = budgets.where((budget) => budget.isOverLimit).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  overCount == 1 ? '1 over' : '$overCount over',
                  style: NoteType.micro.copyWith(color: NoteColors.over),
                ),
              ),
            for (var i = 0; i < budgets.length; i++)
              _BudgetRuledRow(
                budget: budgets[i],
                category: categories[budgets[i].categoryId],
                strongRule: i == budgets.length - 1,
              ),
          ],
        );
      },
    );
  }
}

class _BudgetRuledRow extends StatelessWidget {
  final Budget budget;
  final Category? category;
  final bool strongRule;

  const _BudgetRuledRow({
    required this.budget,
    required this.category,
    required this.strongRule,
  });

  @override
  Widget build(BuildContext context) {
    final spent = budget.currentSpending.toDouble();
    final limit = budget.monthlyLimit.toDouble();
    final over = budget.isOverLimit;
    final symbol = budget.currency.symbol;
    final places = budget.currency.decimalPlaces;
    String money(double value) => '$symbol${value.toStringAsFixed(places)}';

    double green = 0;
    double overFraction = 0;
    if (limit > 0 && spent <= limit) {
      green = spent / limit;
    } else if (spent > 0 && limit > 0) {
      green = (limit / spent).clamp(0.0, 1.0);
      overFraction = 1 - green;
    }

    final overAmount = budget.currentSpending - budget.monthlyLimit;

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
                    Text(
                      category?.name ?? 'Unknown Category',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${budget.month}/${budget.year}',
                      style: const TextStyle(fontSize: 12, color: NoteColors.ink2),
                    ),
                  ],
                ),
              ),
              if (over)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(overAmount.toDouble()),
                      style: NoteType.money.copyWith(
                        fontSize: 22,
                        color: NoteColors.over,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'over',
                      style: NoteType.micro.copyWith(color: NoteColors.over),
                    ),
                  ],
                )
              else
                Text(
                  '${budget.percentageUsed.toStringAsFixed(0)}%',
                  style: NoteType.money.copyWith(
                    fontSize: 22,
                    color: NoteColors.note,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          RuledMeter(
            greenFraction: green,
            overFraction: overFraction,
            markerLabel: over ? money(limit) : null,
          ),
          MeterLegend(start: money(0), end: money(spent)),
        ],
      ),
    );
  }
}

class DashboardLoadingState extends StatelessWidget {
  const DashboardLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading dashboard...'),
        ],
      ),
    );
  }
}

class DashboardErrorState extends StatelessWidget {
  final String error;

  const DashboardErrorState({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: NoteColors.over,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load dashboard',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: NoteColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: NoteColors.ink2),
            ),
          ],
        ),
      ),
    );
  }
}
