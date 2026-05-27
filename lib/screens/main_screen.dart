import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'transacoes_screen.dart';
import 'metas_screen.dart';
import 'relatorios_screen.dart';
import 'perfil_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    HomeScreen(onSeeAllTapped: () => _onTabTapped(1)),
    TransacoesScreen(onHomeTapped: () => _onTabTapped(0)),
    MetasScreen(onHomeTapped: () => _onTabTapped(0)),
    RelatoriosScreen(onHomeTapped: () => _onTabTapped(0)),
    PerfilScreen(onHomeTapped: () => _onTabTapped(0)),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF333333),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            _buildSheetOption(
              icon: Icons.arrow_upward,
              color: const Color(0xFF4CAF50),
              label: 'Adicionar Receita',
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/add-receita');
              },
            ),
            const SizedBox(height: 12),
            _buildSheetOption(
              icon: Icons.arrow_downward,
              color: const Color(0xFFFF5252),
              label: 'Adicionar Despesa',
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/add-despesa');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSheetOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _currentIndex == 0 ? _buildFAB() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: _showAddOptions,
      child: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          color: Color(0xFF4CAF50),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x554CAF50),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      _NavItem(icon: Icons.home_outlined, label: 'Inicio'),
      _NavItem(icon: Icons.swap_horiz, label: 'Transações'),
      _NavItem(icon: Icons.flag_outlined, label: 'Metas'),
      _NavItem(icon: Icons.bar_chart_outlined, label: 'Relatórios'),
      _NavItem(icon: Icons.person_outline, label: 'Perfil'),
    ];

    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        border: Border(top: BorderSide(color: Color(0xFF222222))),
      ),
      child: Row(
        children: [
          ...List.generate(2, (i) => _buildNavItem(items[i], i)),
          Expanded(child: const SizedBox()), // space for FAB — same flex as nav items
          ...List.generate(3, (i) => _buildNavItem(items[i + 2], i + 2)),
        ],
      ),
    );
  }

  Widget _buildNavItem(_NavItem item, int index) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabTapped(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item.icon,
              color: isActive ? const Color(0xFF4CAF50) : const Color(0xFF555555),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                color: isActive ? const Color(0xFF4CAF50) : const Color(0xFF555555),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
