import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../utils/currency_formatter.dart';
import '../providers/transaction_providers.dart';
import '../providers/user_providers.dart';
import '../models/transaction.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_indicator.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback onSeeAllTapped;
  
  const HomeScreen({super.key, required this.onSeeAllTapped});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showBalance = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(),
              const SizedBox(height: 20),
              _buildBalanceCard(),
              const SizedBox(height: 20),
              _buildMonthSummary(),
              const SizedBox(height: 20),
              _buildTransactionsList(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final userName = ref.watch(userNameProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, $userName! 👋',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Vamos organizar suas finanças?',
              style: TextStyle(
                color: Color(0xFF888888),
                fontSize: 13,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/dicas'),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2A2A2A)),
            ),
            child: const Icon(
              Icons.lightbulb_outline,
              color: Color(0xFFE5C07B),
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    final balanceAsync = ref.watch(totalBalanceProvider);
    final summaryAsync = ref.watch(monthSummaryProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2E1A), Color(0xFF0F1F0F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A4A2A), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Saldo total',
                style: TextStyle(
                  color: Color(0xFF88BB88),
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _showBalance = !_showBalance),
                child: Icon(
                  _showBalance ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: const Color(0xFF88BB88),
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          balanceAsync.when(
            data: (balance) => Text(
              _showBalance ? formatBRLSigned(balance) : 'R\$ ••••••',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            loading: () => const Text(
              'Carregando...',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
            error: (err, stack) => const Text(
              'Erro',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: summaryAsync.when(
                  data: (summary) => _buildBalanceStat(
                    icon: Icons.arrow_upward,
                    label: 'Receitas',
                    amount: formatBRL(summary.income),
                    color: const Color(0xFF4CAF50),
                  ),
                  loading: () => _buildBalanceStat(
                    icon: Icons.arrow_upward,
                    label: 'Receitas',
                    amount: '...',
                    color: const Color(0xFF4CAF50),
                  ),
                  error: (error, stack) => _buildBalanceStat(
                    icon: Icons.arrow_upward,
                    label: 'Receitas',
                    amount: 'Erro',
                    color: const Color(0xFF4CAF50),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: const Color(0xFF2A4A2A),
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              Expanded(
                child: summaryAsync.when(
                  data: (summary) => _buildBalanceStat(
                    icon: Icons.arrow_downward,
                    label: 'Despesas',
                    amount: formatBRL(summary.expense),
                    color: const Color(0xFFFF5252),
                  ),
                  loading: () => _buildBalanceStat(
                    icon: Icons.arrow_downward,
                    label: 'Despesas',
                    amount: '...',
                    color: const Color(0xFFFF5252),
                  ),
                  error: (error, stack) => _buildBalanceStat(
                    icon: Icons.arrow_downward,
                    label: 'Despesas',
                    amount: 'Erro',
                    color: const Color(0xFFFF5252),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceStat({
    required IconData icon,
    required String label,
    required String amount,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Color(0xFF888888), fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSummary() {
    final expensesAsync = ref.watch(expensesByCategoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Resumo do mês',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2A2A2A)),
          ),
          child: expensesAsync.when(
            data: (expensesMap) {
              if (expensesMap.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Sem dados para este mês',
                      style: TextStyle(color: Color(0xFF888888), fontSize: 14),
                    ),
                  ),
                );
              }

              final totalExpenses = expensesMap.values.fold<double>(0, (prev, amount) => prev + amount);
              final categories = expensesMap.entries.map((e) {
                final cat = e.key;
                final percentage = totalExpenses > 0 ? e.value / totalExpenses : 0.0;
                return _Category(cat.label, percentage, cat.color);
              }).toList();

              // Sort by value descending
              categories.sort((a, b) => b.value.compareTo(a.value));

              return Row(
                children: [
                  SizedBox(
                    width: 110,
                    height: 110,
                    child: CustomPaint(
                      painter: _DonutChartPainter(categories),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Gastos por',
                              style: TextStyle(color: Color(0xFF666666), fontSize: 9),
                            ),
                            Text(
                              'categoria',
                              style: TextStyle(color: Color(0xFF666666), fontSize: 9),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: categories.map((c) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: c.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  c.name,
                                  style: const TextStyle(
                                    color: Color(0xFFCCCCCC),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                '${(c.value * 100).toInt()}%',
                                style: const TextStyle(
                                  color: Color(0xFF888888),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
            loading: () => const LoadingIndicator(),
            error: (err, stack) => const Center(
              child: Text(
                'Erro ao carregar',
                style: TextStyle(color: Color(0xFFFF5252)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList() {
    final transactionsAsync = ref.watch(transactionListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Últimas movimentações',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: widget.onSeeAllTapped,
              child: const Text(
                'Ver todas',
                style: TextStyle(
                  color: Color(0xFF4CAF50),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        transactionsAsync.when(
          data: (transactions) {
            if (transactions.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long,
                title: 'Nenhuma transação',
                subtitle: 'Você ainda não possui movimentações recentes.',
              );
            }
            // Take 3 last transactions
            final recent = transactions.take(3).toList();
            return Column(
              children: recent.map((t) => _buildTransactionItem(t)).toList(),
            );
          },
          loading: () => const LoadingIndicator(),
          error: (err, stack) => const Center(
            child: Text(
              'Erro ao carregar',
              style: TextStyle(color: Color(0xFFFF5252)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(Transaction t) {
    final isPositive = t.type == TransactionType.income;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: t.category.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(t.category.icon, color: t.category.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  t.category.label,
                  style: const TextStyle(color: Color(0xFF888888), fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isPositive ? '+' : '-'}${formatBRL(t.amount)}',
                style: TextStyle(
                  color: isPositive ? const Color(0xFF4CAF50) : const Color(0xFFFF5252),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                formatDate(t.date),
                style: const TextStyle(color: Color(0xFF666666), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

}

// ─── Data models ────────────────────────────────────────────────────────────

class _Category {
  final String name;
  final double value;
  final Color color;
  const _Category(this.name, this.value, this.color);
}

// ─── Donut chart painter ─────────────────────────────────────────────────────

class _DonutChartPainter extends CustomPainter {
  final List<_Category> categories;
  _DonutChartPainter(this.categories);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 18.0;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    double startAngle = -math.pi / 2;

    for (final cat in categories) {
      final sweepAngle = 2 * math.pi * cat.value;
      final paint = Paint()
        ..color = cat.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      // Draw arc for this category
      canvas.drawArc(rect, startAngle, sweepAngle - 0.04, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
