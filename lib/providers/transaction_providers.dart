import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/transaction_repository.dart';
import '../models/transaction.dart';
import 'user_providers.dart';

// ── Repository ─────────────────────────────────────────────────────────────

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

// ── State ──────────────────────────────────────────────────────────────────

/// Null = modo "Este ano" (todos os meses do ano corrente).
/// Non-null = mês específico.
final selectedMonthProvider = StateProvider<DateTime?>((ref) {
  return DateTime.now();
});

// ── Queries ────────────────────────────────────────────────────────────────

final transactionListProvider = FutureProvider<List<Transaction>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final selectedMonth = ref.watch(selectedMonthProvider);
  final userId = ref.watch(currentUserIdProvider) ?? '';

  if (selectedMonth == null) {
    final all = await repo.getAll(userId: userId);
    final year = DateTime.now().year;
    return all.where((t) => t.date.year == year).toList();
  }
  return repo.getByMonth(selectedMonth.year, selectedMonth.month, userId: userId);
});

final monthSummaryProvider = FutureProvider<({double income, double expense})>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final selectedMonth = ref.watch(selectedMonthProvider);
  final userId = ref.watch(currentUserIdProvider) ?? '';

  if (selectedMonth == null) {
    final list = await ref.watch(transactionListProvider.future);
    double income = 0;
    double expense = 0;
    for (final t in list) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return (income: income, expense: expense);
  }
  return repo.getMonthSummary(selectedMonth.year, selectedMonth.month, userId: userId);
});

final totalBalanceProvider = FutureProvider<double>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider) ?? '';
  return repo.getTotalBalance(userId: userId);
});

final expensesByCategoryProvider = FutureProvider<Map<TransactionCategory, double>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final selectedMonth = ref.watch(selectedMonthProvider);
  final userId = ref.watch(currentUserIdProvider) ?? '';

  if (selectedMonth == null) {
    final list = await ref.watch(transactionListProvider.future);
    final map = <TransactionCategory, double>{};
    for (final t in list) {
      if (t.type == TransactionType.expense) {
        map[t.category] = (map[t.category] ?? 0) + t.amount;
      }
    }
    return map;
  }
  return repo.getExpensesByCategory(
    year: selectedMonth.year,
    month: selectedMonth.month,
    userId: userId,
  );
});
