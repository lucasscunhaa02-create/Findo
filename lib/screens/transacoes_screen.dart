import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/currency_formatter.dart';
import '../providers/transaction_providers.dart';
import '../models/transaction.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_indicator.dart';
import 'add_transaction_screen.dart';

class TransacoesScreen extends ConsumerStatefulWidget {
  final VoidCallback onHomeTapped;
  const TransacoesScreen({super.key, required this.onHomeTapped});

  @override
  ConsumerState<TransacoesScreen> createState() => _TransacoesScreenState();
}

class _TransacoesScreenState extends ConsumerState<TransacoesScreen> {
  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: widget.onHomeTapped,
        ),
        title: const Text(
          'Transações',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: transactionsAsync.when(
          data: (transactions) {
            if (transactions.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Nenhuma transação ainda',
                subtitle: 'Adicione sua primeira receita ou despesa para começar a acompanhar.',
              );
            }

            // Group by month
            final grouped = <String, List<Transaction>>{};
            for (final t in transactions) {
              final month = formatMonthYear(t.date);
              if (!grouped.containsKey(month)) {
                grouped[month] = [];
              }
              grouped[month]!.add(t);
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: grouped.length,
              itemBuilder: (context, index) {
                final month = grouped.keys.elementAt(index);
                final items = grouped[month]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _buildMonthSection(month, items),
                );
              },
            );
          },
          loading: () => const LoadingIndicator(),
          error: (error, stack) => Center(
            child: Text(
              'Erro ao carregar transações: $error',
              style: const TextStyle(color: Color(0xFFFF5252)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSection(String month, List<Transaction> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          month,
          style: const TextStyle(
            color: Color(0xFF888888),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((t) => _TransactionItemWidget(transaction: t)),
      ],
    );
  }
}

class _TransactionItemWidget extends ConsumerWidget {
  final Transaction transaction;

  const _TransactionItemWidget({required this.transaction});

  void _showOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF333333),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.white),
                title: const Text('Editar', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => AddTransactionScreen(
                        isReceita: transaction.type == TransactionType.income,
                        existing: transaction,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Color(0xFFFF5252)),
                title: const Text('Excluir', style: TextStyle(color: Color(0xFFFF5252))),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(context, ref);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Excluir transação', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Tem certeza que deseja excluir esta transação?',
          style: TextStyle(color: Color(0xFFDDDDDD)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF888888))),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final repo = ref.read(transactionRepositoryProvider);
              await repo.delete(transaction.id);
              ref.invalidate(transactionListProvider);
              ref.invalidate(totalBalanceProvider);
              ref.invalidate(monthSummaryProvider);
              ref.invalidate(expensesByCategoryProvider);
            },
            child: const Text('Excluir', style: TextStyle(color: Color(0xFFFF5252))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPositive = transaction.type == TransactionType.income;
    return GestureDetector(
      onLongPress: () => _showOptions(context, ref),
      child: Container(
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
                color: transaction.category.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(transaction.category.icon, color: transaction.category.color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    transaction.category.label,
                    style: const TextStyle(color: Color(0xFF888888), fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isPositive ? '+' : '-'}${formatBRL(transaction.amount)}',
                  style: TextStyle(
                    color: isPositive ? const Color(0xFF4CAF50) : const Color(0xFFFF5252),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  formatDate(transaction.date),
                  style: const TextStyle(color: Color(0xFF666666), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
