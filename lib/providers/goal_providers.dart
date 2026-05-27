import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/goal_repository.dart';
import '../models/goal.dart';
import 'user_providers.dart';

// ── Repository ─────────────────────────────────────────────────────────────

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository();
});

// ── Queries ────────────────────────────────────────────────────────────────

final goalListProvider = FutureProvider<List<Goal>>((ref) async {
  final repo = ref.watch(goalRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider) ?? '';
  return repo.getAll(userId: userId);
});
