import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_providers.dart';
import '../utils/currency_formatter.dart';
import '../providers/transaction_providers.dart';

class PerfilScreen extends ConsumerStatefulWidget {
  final VoidCallback onHomeTapped;
  const PerfilScreen({super.key, required this.onHomeTapped});

  @override
  ConsumerState<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends ConsumerState<PerfilScreen> {
  bool _editingName = false;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _startEditing() {
    _nameController.text = ref.read(userNameProvider);
    setState(() => _editingName = true);
  }

  void _saveName() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      ref.read(userNameProvider.notifier).state = name;
    }
    setState(() => _editingName = false);
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userNameProvider);
    final balanceAsync = ref.watch(totalBalanceProvider);
    final summaryAsync = ref.watch(monthSummaryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // ── Header ────────────────────────────────────────────────────
              Row(
                children: [
                  GestureDetector(
                    onTap: widget.onHomeTapped,
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Perfil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Avatar + Name ─────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFF2196F3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_editingName)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 180,
                            child: TextField(
                              controller: _nameController,
                              autofocus: true,
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                border: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF4CAF50))),
                                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF4CAF50))),
                                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF444444))),
                              ),
                              onSubmitted: (_) => _saveName(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _saveName,
                            child: const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 28),
                          ),
                        ],
                      )
                    else
                      GestureDetector(
                        onTap: _startEditing,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.edit, color: Color(0xFF888888), size: 18),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Stats ─────────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A2E1A), Color(0xFF0F1F0F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF2A4A2A)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStat(
                        label: 'Saldo total',
                        value: balanceAsync.when(
                          data: (b) => formatBRL(b),
                          loading: () => '...',
                          error: (error, stack) => 'Erro',
                        ),
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: const Color(0xFF2A4A2A),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(
                      child: _buildStat(
                        label: 'Receitas (mês)',
                        value: summaryAsync.when(
                          data: (s) => formatBRL(s.income),
                          loading: () => '...',
                          error: (error, stack) => 'Erro',
                        ),
                        color: const Color(0xFF88BB88),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: const Color(0xFF2A4A2A),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(
                      child: _buildStat(
                        label: 'Despesas (mês)',
                        value: summaryAsync.when(
                          data: (s) => formatBRL(s.expense),
                          loading: () => '...',
                          error: (error, stack) => 'Erro',
                        ),
                        color: const Color(0xFFFF5252),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Achievements banner ────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2A4A2A), Color(0xFF1A2E1A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 48)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Continue assim!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Você está no caminho certo para a liberdade financeira.',
                            style: TextStyle(
                              color: Color(0xFFDDDDDD),
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Achievements grid ──────────────────────────────────────────
              const Text(
                'Conquistas desbloqueadas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
                children: [
                  _buildBadge(Icons.monetization_on, const Color(0xFF2196F3), 'Primeiro\nPasso'),
                  _buildBadge(Icons.assignment_turned_in, const Color(0xFF4CAF50), 'Controlador\nIniciante'),
                  _buildBadge(Icons.verified, const Color(0xFF8BC34A), 'Meta\nAlcançada'),
                  _buildBadge(Icons.savings, const Color(0xFF009688), 'Poupador'),
                  _buildBadge(Icons.star, const Color(0xFFFF5252), 'Mais\nOrganizado'),
                  _buildBadge(Icons.rocket_launch, const Color(0xFFFF9800), 'Foco Total'),
                ],
              ),

              const SizedBox(height: 32),

              // ── Logout ────────────────────────────────────────────────────
              GestureDetector(
                onTap: () async {
                  final nav = Navigator.of(context);
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1A1A1A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: const Text('Sair da conta', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text('Tem certeza que deseja sair?', style: TextStyle(color: Color(0xFF888888))),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancelar', style: TextStyle(color: Color(0xFF888888))),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Sair', style: TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && mounted) {
                    ref.read(userNameProvider.notifier).state = 'Usuário';
                    ref.read(currentUserIdProvider.notifier).state = null;
                    nav.pushNamedAndRemoveUntil('/login', (_) => false);
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFF5252).withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: Color(0xFFFF5252), size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Sair da conta',
                        style: TextStyle(
                          color: Color(0xFFFF5252),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat({required String label, required String value, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF888888), fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBadge(IconData icon, Color color, String label) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFCCCCCC),
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
