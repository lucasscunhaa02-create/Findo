import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../utils/currency_formatter.dart';
import '../providers/transaction_providers.dart';
import '../models/transaction.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_indicator.dart';

class RelatoriosScreen extends ConsumerStatefulWidget {
  final VoidCallback onHomeTapped;
  const RelatoriosScreen({super.key, required this.onHomeTapped});

  @override
  ConsumerState<RelatoriosScreen> createState() => _RelatoriosScreenState();
}

class _RelatoriosScreenState extends ConsumerState<RelatoriosScreen> {
  String _selectedPeriod = 'Este mês';
  final List<String> _periods = ['Este mês', 'Mês passado', 'Este ano'];

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(monthSummaryProvider);
    final expensesAsync = ref.watch(expensesByCategoryProvider);
    final transactionsAsync = ref.watch(transactionListProvider);
    final selectedMonth = ref.watch(selectedMonthProvider); // To know if it's month or year

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // ── Header ─────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onHomeTapped,
                        child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Relatórios',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  _buildPeriodDropdown(),
                ],
              ),

              const SizedBox(height: 24),

              // ── Receitas x Despesas ────────────────────────────────────
              const Text(
                'Receitas x Despesas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF2A2A2A)),
                ),
                child: Column(
                  children: [
                    // Totals row
                    Row(
                      children: [
                        Expanded(
                          child: summaryAsync.when(
                            data: (summary) => _buildTotalChip(
                              label: 'Receitas',
                              value: formatBRL(summary.income),
                              color: const Color(0xFF4CAF50),
                            ),
                            loading: () => _buildTotalChip(
                              label: 'Receitas',
                              value: '...',
                              color: const Color(0xFF4CAF50),
                            ),
                            error: (error, stack) => _buildTotalChip(
                              label: 'Receitas',
                              value: 'Erro',
                              color: const Color(0xFF4CAF50),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: summaryAsync.when(
                            data: (summary) => _buildTotalChip(
                              label: 'Despesas',
                              value: formatBRL(summary.expense),
                              color: const Color(0xFFFF5252),
                            ),
                            loading: () => _buildTotalChip(
                              label: 'Despesas',
                              value: '...',
                              color: const Color(0xFFFF5252),
                            ),
                            error: (error, stack) => _buildTotalChip(
                              label: 'Despesas',
                              value: 'Erro',
                              color: const Color(0xFFFF5252),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Bar chart
                    transactionsAsync.when(
                      data: (transactions) {
                        final bars = _buildBars(transactions, isYear: selectedMonth == null);
                        return Column(
                          children: [
                            SizedBox(
                              height: 120,
                              child: CustomPaint(
                                painter: _BarChartPainter(bars),
                                size: const Size(double.infinity, 120),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // X-axis labels
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: bars.map((b) {
                                return Text(
                                  b.label,
                                  style: const TextStyle(
                                    color: Color(0xFF666666),
                                    fontSize: 10,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        );
                      },
                      loading: () => const SizedBox(
                        height: 120,
                        child: LoadingIndicator(),
                      ),
                      error: (err, stack) => const SizedBox(
                        height: 120,
                        child: Center(child: Text('Erro ao carregar', style: TextStyle(color: Color(0xFFFF5252)))),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Gastos por categoria ───────────────────────────────────
              const Text(
                'Gastos por categoria',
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
                      return const EmptyState(
                        icon: Icons.pie_chart_outline,
                        title: 'Sem dados',
                        subtitle: 'Não há dados para este período',
                      );
                    }

                    final totalExpenses = expensesMap.values.fold<double>(0, (prev, amount) => prev + amount);
                    final categories = expensesMap.entries.map((e) {
                      final cat = e.key;
                      final percentage = totalExpenses > 0 ? e.value / totalExpenses : 0.0;
                      return _Category(cat.label, percentage, cat.color, e.value);
                    }).toList();

                    categories.sort((a, b) => b.value.compareTo(a.value));

                    return Column(
                      children: [
                        SizedBox(
                          height: 160,
                          child: CustomPaint(
                            painter: _DonutChartPainter(categories),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    formatBRL(totalExpenses),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Total despesas',
                                    style: TextStyle(color: Color(0xFF666666), fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        ...categories.map((c) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: c.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    c.name,
                                    style: const TextStyle(
                                      color: Color(0xFFDDDDDD),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  formatBRL(c.amount),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    '${(c.value * 100).toInt()}%',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Color(0xFF888888),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    );
                  },
                  loading: () => const LoadingIndicator(),
                  error: (error, stack) => const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text('Erro ao carregar', style: TextStyle(color: Color(0xFFFF5252))),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodDropdown() {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedPeriod,
          dropdownColor: const Color(0xFF1E1E1E),
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF888888), size: 18),
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
          items: _periods.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
          onChanged: (val) {
            if (val == null) return;
            setState(() => _selectedPeriod = val);
            final now = DateTime.now();
            if (val == 'Este mês') {
              ref.read(selectedMonthProvider.notifier).state = now;
            } else if (val == 'Mês passado') {
              ref.read(selectedMonthProvider.notifier).state = DateTime(now.year, now.month - 1);
            } else {
              ref.read(selectedMonthProvider.notifier).state = null; // Year mode
            }
          },
        ),
      ),
    );
  }

  Widget _buildTotalChip({required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                color == const Color(0xFF4CAF50) ? Icons.arrow_upward : Icons.arrow_downward,
                color: color,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(color: Color(0xFF888888), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  List<_BarData> _buildBars(List<Transaction> txs, {required bool isYear}) {
    if (txs.isEmpty) {
      if (isYear) {
        return List.generate(6, (i) => _BarData(label: 'M${i+1}', income: 0, expense: 0));
      }
      return const [
        _BarData(label: 'Sem 1', income: 0, expense: 0),
        _BarData(label: 'Sem 2', income: 0, expense: 0),
        _BarData(label: 'Sem 3', income: 0, expense: 0),
        _BarData(label: 'Sem 4', income: 0, expense: 0),
      ];
    }

    if (isYear) {
      // Group by month
      final map = <int, _BarData>{};
      for (final t in txs) {
        final m = t.date.month;
        final curr = map[m] ?? _BarData(label: _shortMonth(m), income: 0, expense: 0);
        if (t.type == TransactionType.income) {
          map[m] = _BarData(label: curr.label, income: curr.income + t.amount, expense: curr.expense);
        } else {
          map[m] = _BarData(label: curr.label, income: curr.income, expense: curr.expense + t.amount);
        }
      }
      // Get the 6 months with the most activity, or just Jan-Jun, etc.
      // Better: just get the active months, up to 6 to fit the screen
      final keys = map.keys.toList()..sort();
      // If there are more than 6, take the last 6
      final displayKeys = keys.length > 6 ? keys.sublist(keys.length - 6) : keys;
      return displayKeys.map((k) => map[k]!).toList();
    } else {
      // Group by week (1-7, 8-14, 15-21, 22+)
      final w1 = _BarData(label: 'S1', income: 0, expense: 0);
      final w2 = _BarData(label: 'S2', income: 0, expense: 0);
      final w3 = _BarData(label: 'S3', income: 0, expense: 0);
      final w4 = _BarData(label: 'S4', income: 0, expense: 0);
      var mw1 = w1, mw2 = w2, mw3 = w3, mw4 = w4;

      for (final t in txs) {
        final d = t.date.day;
        if (d <= 7) {
          if (t.type == TransactionType.income) {
            mw1 = _BarData(label: 'S1', income: mw1.income + t.amount, expense: mw1.expense);
          } else {
            mw1 = _BarData(label: 'S1', income: mw1.income, expense: mw1.expense + t.amount);
          }
        } else if (d <= 14) {
          if (t.type == TransactionType.income) {
            mw2 = _BarData(label: 'S2', income: mw2.income + t.amount, expense: mw2.expense);
          } else {
            mw2 = _BarData(label: 'S2', income: mw2.income, expense: mw2.expense + t.amount);
          }
        } else if (d <= 21) {
          if (t.type == TransactionType.income) {
            mw3 = _BarData(label: 'S3', income: mw3.income + t.amount, expense: mw3.expense);
          } else {
            mw3 = _BarData(label: 'S3', income: mw3.income, expense: mw3.expense + t.amount);
          }
        } else {
          if (t.type == TransactionType.income) {
            mw4 = _BarData(label: 'S4', income: mw4.income + t.amount, expense: mw4.expense);
          } else {
            mw4 = _BarData(label: 'S4', income: mw4.income, expense: mw4.expense + t.amount);
          }
        }
      }
      return [mw1, mw2, mw3, mw4];
    }
  }

  String _shortMonth(int m) {
    const months = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
    return months[m - 1];
  }
}

// ── Models ───────────────────────────────────────────────────────────────────

class _BarData {
  final String label;
  final double income;
  final double expense;
  const _BarData({required this.label, required this.income, required this.expense});
}

class _Category {
  final String name;
  final double value; // Percentage 0-1
  final Color color;
  final double amount;
  const _Category(this.name, this.value, this.color, this.amount);
}

// ── Bar chart painter ────────────────────────────────────────────────────────

class _BarChartPainter extends CustomPainter {
  final List<_BarData> bars;
  _BarChartPainter(this.bars);

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    // Find max value to scale the bars
    double maxVal = 0.1; // prevent division by zero
    for (final b in bars) {
      if (b.income > maxVal) maxVal = b.income;
      if (b.expense > maxVal) maxVal = b.expense;
    }

    final barWidth = (size.width / bars.length) * 0.4;
    final spacing = (size.width / bars.length) * 0.6;
    final innerSpacing = barWidth * 0.2; // space between income/expense bars

    final incomePaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.fill;
    final expensePaint = Paint()
      ..color = const Color(0xFFFF5252)
      ..style = PaintingStyle.fill;
    final trackPaint = Paint()
      ..color = const Color(0xFF2A2A2A)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < bars.length; i++) {
      final b = bars[i];
      final xOffset = i * (barWidth * 2 + innerSpacing + spacing) + spacing / 2;

      // Draw tracks
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(xOffset, 0, barWidth, size.height),
          const Radius.circular(4),
        ),
        trackPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(xOffset + barWidth + innerSpacing, 0, barWidth, size.height),
          const Radius.circular(4),
        ),
        trackPaint,
      );

      // Draw values
      final h1 = (b.income / maxVal) * size.height;
      final h2 = (b.expense / maxVal) * size.height;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(xOffset, size.height - h1, barWidth, h1),
          const Radius.circular(4),
        ),
        incomePaint,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(xOffset + barWidth + innerSpacing, size.height - h2, barWidth, h2),
          const Radius.circular(4),
        ),
        expensePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ── Donut chart painter ──────────────────────────────────────────────────────

class _DonutChartPainter extends CustomPainter {
  final List<_Category> categories;
  _DonutChartPainter(this.categories);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2) * 0.85;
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

      canvas.drawArc(rect, startAngle, sweepAngle - 0.04, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
