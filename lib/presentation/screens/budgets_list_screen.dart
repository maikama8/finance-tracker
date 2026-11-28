import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/category.dart';
import '../../application/state/auth_provider.dart';
import '../../application/state/budget_provider.dart';
import '../../application/state/dashboard_provider.dart';
import '../theme/note_ledger_theme.dart';
import '../widgets/budget_alert_banner.dart';
import '../widgets/note_chrome.dart';
import 'add_edit_budget_screen.dart';

/// Screen displaying all budgets with spending progress bars
class BudgetsListScreen extends ConsumerWidget {
  const BudgetsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final budgetTracker = ref.watch(budgetTrackerProvider);
    final categoryService = ref.watch(categoryServiceProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view budgets')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddEditBudgetScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Budget>>(
        future: budgetTracker.getAll(user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading budgets: ${snapshot.error}'),
            );
          }

          final budgets = snapshot.data ?? [];

          if (budgets.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Trigger a rebuild by invalidating the provider
              ref.invalidate(budgetTrackerProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: budgets.length + 1, // +1 for alert banner
              itemBuilder: (context, index) {
                // First item is the alert banner
                if (index == 0) {
                  return const BudgetAlertBanner();
                }
                
                final budget = budgets[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FutureBuilder<Category?>(
                    future: categoryService.getCategoryById(budget.categoryId),
                    builder: (context, categorySnapshot) {
                      final category = categorySnapshot.data;
                      return _BudgetCard(
                        budget: budget,
                        category: category,
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddEditBudgetScreen(
                                budgetId: budget.id,
                              ),
                            ),
                          );
                        },
                        onDelete: () async {
                          final confirmed = await _showDeleteConfirmation(
                            context,
                            category?.name ?? 'this budget',
                          );
                          if (confirmed == true) {
                            await budgetTracker.delete(budget.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Budget deleted'),
                                ),
                              );
                              // Trigger rebuild
                              ref.invalidate(budgetTrackerProvider);
                            }
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditBudgetScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 88,
            color: const Color(0xFF0F5136),
          ),
          const SizedBox(height: 16),
          Text(
            'No Budgets Yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first budget to track spending',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddEditBudgetScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Create Budget'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(
    BuildContext context,
    String categoryName,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Budget'),
        content: Text(
          'Are you sure you want to delete the budget for "$categoryName"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF9C2A18)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// Widget displaying a single budget card with progress bar
class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final Category? category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetCard({
    required this.budget,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = budget.percentageUsed.toDouble();
    final spent = budget.currentSpending.toDouble();
    final limit = budget.monthlyLimit.toDouble();
    final symbol = budget.currency.symbol;
    final places = budget.currency.decimalPlaces;
    String money(double value) => '$symbol${value.toStringAsFixed(places)}';

    final progressColor = budget.isOverLimit
        ? NoteColors.over
        : (budget.isNearLimit ? NoteColors.ink2 : NoteColors.note);

    double green = 0;
    double overFraction = 0;
    if (limit > 0 && spent <= limit) {
      green = spent / limit;
    } else if (spent > 0 && limit > 0) {
      green = (limit / spent).clamp(0.0, 1.0);
      overFraction = 1 - green;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with category and actions
            Row(
              children: [
                if (category != null) ...[
                  Text(
                    category!.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category?.name ?? 'Unknown Category',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${budget.month}/${budget.year}',
                        style: TextStyle(
                          fontSize: 14,
                          color: NoteColors.ink2,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: NoteColors.over),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: NoteColors.over)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (budget.isOverLimit)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${money((budget.currentSpending - budget.monthlyLimit).toDouble())} over',
                  style: NoteType.money.copyWith(fontSize: 18, color: NoteColors.over),
                ),
              ),
            RuledMeter(
              greenFraction: green,
              overFraction: overFraction,
              markerLabel: budget.isOverLimit ? money(limit) : null,
            ),
            MeterLegend(start: money(0), end: money(spent)),
            const SizedBox(height: 12),

            // Spending details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spent',
                      style: const TextStyle(
                        fontSize: 12,
                        color: NoteColors.ink2,
                      ),
                    ),
                    Text(
                      '${budget.currency.symbol}${budget.currentSpending.toStringAsFixed(budget.currency.decimalPlaces)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Percentage',
                      style: const TextStyle(
                        fontSize: 12,
                        color: NoteColors.ink2,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Limit',
                      style: const TextStyle(
                        fontSize: 12,
                        color: NoteColors.ink2,
                      ),
                    ),
                    Text(
                      '${budget.currency.symbol}${budget.monthlyLimit.toStringAsFixed(budget.currency.decimalPlaces)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Alert indicator
            if (budget.isOverLimit || budget.isNearLimit) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: budget.isOverLimit ? NoteColors.overTint : NoteColors.paperLo,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: budget.isOverLimit ? NoteColors.over : NoteColors.hairStrong,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      budget.isOverLimit
                          ? Icons.error_outline
                          : Icons.warning_amber_outlined,
                      size: 20,
                      color: progressColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        budget.isOverLimit
                            ? 'Budget exceeded!'
                            : 'Approaching budget limit',
                        style: TextStyle(
                          fontSize: 14,
                          color: progressColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
