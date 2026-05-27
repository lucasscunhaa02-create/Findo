import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/login_screen.dart';
import 'screens/cadastro_screen.dart';
import 'screens/main_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/metas_screen.dart';
import 'screens/relatorios_screen.dart';
import 'screens/transacoes_screen.dart';
import 'screens/perfil_screen.dart';
import 'screens/dicas_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  runApp(
    const ProviderScope(
      child: FindoApp(),
    ),
  );
}

class FindoApp extends StatelessWidget {
  const FindoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinDo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF4CAF50),
          surface: const Color(0xFF1A1A1A),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/cadastro': (context) => const CadastroScreen(),
        '/home': (context) => const MainScreen(),
        '/add-receita': (context) =>
            const AddTransactionScreen(isReceita: true),
        '/add-despesa': (context) =>
            const AddTransactionScreen(isReceita: false),
        '/metas': (context) => MetasScreen(onHomeTapped: () => Navigator.pushReplacementNamed(context, '/home')),
        '/relatorios': (context) => RelatoriosScreen(onHomeTapped: () => Navigator.pushReplacementNamed(context, '/home')),
        '/transacoes': (context) => TransacoesScreen(onHomeTapped: () => Navigator.pushReplacementNamed(context, '/home')),
        '/perfil': (context) => PerfilScreen(onHomeTapped: () => Navigator.pushReplacementNamed(context, '/home')),
        '/dicas': (context) => const DicasScreen(),
      },
    );
  }
}
