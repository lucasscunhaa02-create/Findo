import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../utils/currency_formatter.dart';
import '../models/goal.dart';
import '../providers/goal_providers.dart';
import 'add_goal_screen.dart';

class MetaDetailScreen extends ConsumerStatefulWidget {
  final Goal meta;

  const MetaDetailScreen({super.key, required this.meta});

  @override
  ConsumerState<MetaDetailScreen> createState() => _MetaDetailScreenState();
}

class _MetaDetailScreenState extends ConsumerState<MetaDetailScreen> {
  void _showAddContributionDialog(Goal currentMeta) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          final amountText = controller.text.replaceAll(',', '.');
          final amount = double.tryParse(amountText) ?? 0.0;
          final remaining = currentMeta.targetAmount - currentMeta.savedAmount;
          final isValid = amount > 0 && amount <= remaining;

          return AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            title: const Text('Adicionar valor', style: TextStyle(color: Colors.white)),
            content: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              onChanged: (_) => setStateDialog(() {}),
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: const TextStyle(color: Color(0xFF555555)),
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF4CAF50))),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF4CAF50))),
                errorText: amount > remaining ? 'Não pode exceder o que falta' : null,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar', style: TextStyle(color: Color(0xFF888888))),
              ),
              TextButton(
                onPressed: isValid
                    ? () async {
                        Navigator.pop(ctx);
                        final repo = ref.read(goalRepositoryProvider);
                        await repo.addContribution(currentMeta.id, amount);
                        ref.invalidate(goalListProvider);
                      }
                    : null,
                child: Text('Adicionar', style: TextStyle(color: isValid ? const Color(0xFF4CAF50) : const Color(0xFF444444))),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(Goal currentMeta) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Excluir meta', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Tem certeza que deseja excluir esta meta?',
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
              final repo = ref.read(goalRepositoryProvider);
              await repo.delete(currentMeta.id);
              ref.invalidate(goalListProvider);
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Excluir', style: TextStyle(color: Color(0xFFFF5252))),
          ),
        ],
      ),
    );
  }

  void _showMenu(Goal currentMeta) {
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
                title: const Text('Editar meta', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => AddGoalScreen(existing: currentMeta),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Color(0xFFFF5252)),
                title: const Text('Excluir meta', style: TextStyle(color: Color(0xFFFF5252))),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(currentMeta);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read goals to keep the detail screen updated
    final goals = ref.watch(goalListProvider).valueOrNull ?? [];
    final meta = goals.firstWhere((g) => g.id == widget.meta.id, orElse: () => widget.meta);

    final pct = (meta.progress * 100).toInt();
    final remaining = math.max(0.0, meta.targetAmount - meta.savedAmount);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            meta.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            formatBRL(meta.targetAmount),
                            style: const TextStyle(
                              color: Color(0xFF888888),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showMenu(meta),
                      icon: const Icon(Icons.more_vert, color: Color(0xFF888888), size: 22),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Circular progress ────────────────────────────────────────
              SizedBox(
                width: 160,
                height: 160,
                child: CustomPaint(
                  painter: _CircularProgressPainter(meta.progress, meta.color),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$pct%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'da meta',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Saved / Remaining ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF2A2A2A)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStat(
                          label: 'Já guardado',
                          value: formatBRL(meta.savedAmount),
                          color: const Color(0xFF4CAF50),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: const Color(0xFF2A2A2A),
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      Expanded(
                        child: _buildStat(
                          label: 'Falta para completar',
                          value: formatBRL(remaining),
                          color: const Color(0xFFFF5252),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Button to add contribution ───────────────────────────────
              if (!meta.isCompleted)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _showAddContributionDialog(meta),
                    child: const Text('Adicionar valor', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF888888), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            )),
      ],
    );
  }
}

// ── Circular progress painter ────────────────────────────────────────────────

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _CircularProgressPainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 14.0;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF2A2A2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress arc
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
