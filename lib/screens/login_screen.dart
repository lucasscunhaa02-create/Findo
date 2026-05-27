import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/findo_logo.dart';
import '../widgets/findo_text_field.dart';
import '../widgets/findo_button.dart';
import '../providers/user_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),

              // Logo
              const FindoLogo(),

              const SizedBox(height: 48),

              // Welcome text
              const Text(
                'Bem-vindo de volta!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Faça login para continuar',
                style: TextStyle(
                  color: Color(0xFF888888),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 36),

              // Email field
              FindoTextField(
                controller: _emailController,
                hint: 'E-mail',
                prefixIcon: Icons.email_outlined,
              ),

              const SizedBox(height: 16),

              // Password field
              FindoTextField(
                controller: _passwordController,
                hint: 'Senha',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF888888),
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Um link de recuperação foi enviado para seu e-mail.'),
                        backgroundColor: Color(0xFF4CAF50),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text(
                    'Esqueceu a senha?',
                    style: TextStyle(
                      color: Color(0xFF4CAF50),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Login button
              _isLoading
                ? const CircularProgressIndicator(color: Color(0xFF4CAF50))
                : FindoButton(
                    label: 'Entrar',
                    onPressed: () async {
                      final email = _emailController.text.trim();
                      final senha = _passwordController.text;
                      
                      final messenger = ScaffoldMessenger.of(context);
                      final nav = Navigator.of(context);

                      if (email.isEmpty || senha.isEmpty) {
                        messenger.showSnackBar(const SnackBar(content: Text('Preencha e-mail e senha')));
                        return;
                      }

                      setState(() => _isLoading = true);
                      
                      final repo = ref.read(userRepositoryProvider);
                      final user = await repo.login(email, senha);
                      
                      if (!mounted) return;
                      setState(() => _isLoading = false);

                      if (user != null) {
                        ref.read(userNameProvider.notifier).state = user.name;
                        ref.read(currentUserIdProvider.notifier).state = user.id;
                        nav.pushReplacementNamed('/home');
                      } else {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('E-mail ou senha incorretos.'),
                            backgroundColor: Color(0xFFFF5252),
                          ),
                        );
                      }
                    },
                  ),

              const SizedBox(height: 28),

              // Register link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Ainda não tem conta? ',
                    style: TextStyle(
                      color: Color(0xFF888888),
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/cadastro');
                    },
                    child: const Text(
                      'Cadastre-se',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
