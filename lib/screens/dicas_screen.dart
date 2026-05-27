import 'package:flutter/material.dart';

class DicasScreen extends StatelessWidget {
  const DicasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        title: const Text(
          'Dicas para você 💡',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildDicaCard(
              icon: Icons.pie_chart_outline,
              title: 'Regra 50/30/20',
              subtitle: '50% para necessidades, 30% para vontades e 20% para poupança.',
            ),
            _buildDicaCard(
              icon: Icons.shopping_bag_outlined,
              title: 'Evite compras por impulso',
              subtitle: 'Espere 24h antes de comprar algo que não é essencial.',
            ),
            _buildDicaCard(
              icon: Icons.trending_up,
              title: 'Acompanhe seus gastos',
              subtitle: 'Registrar tudo é o primeiro passo para ter controle.',
            ),
            _buildDicaCard(
              icon: Icons.star_border,
              title: 'Tenha metas claras',
              subtitle: 'Defina objetivos e acompanhe seu progresso sempre.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDicaCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF2A4A2A),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF4CAF50), width: 1.5),
            ),
            child: Icon(icon, color: const Color(0xFF4CAF50), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF888888),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
