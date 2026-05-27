import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../widgets/findo_logo.dart';
import '../widgets/findo_text_field.dart';
import '../widgets/findo_button.dart';
import '../models/user.dart';
import '../providers/user_providers.dart';

class CadastroScreen extends ConsumerStatefulWidget {
  const CadastroScreen({super.key});

  @override
  ConsumerState<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends ConsumerState<CadastroScreen> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  bool _obscureSenha = true;
  bool _obscureConfirmar = true;
  bool _aceitouTermos = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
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
              const SizedBox(height: 16),

              // Back button
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              const SizedBox(height: 24),

              // Logo
              const FindoLogo(),

              const SizedBox(height: 28),

              // Title
              const Text(
                'Crie sua conta',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),

              const SizedBox(height: 28),

              // Nome completo
              FindoTextField(
                controller: _nomeController,
                hint: 'Nome completo',
                prefixIcon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              // Email
              FindoTextField(
                controller: _emailController,
                hint: 'E-mail',
                prefixIcon: Icons.email_outlined,
              ),

              const SizedBox(height: 16),

              // Senha
              FindoTextField(
                controller: _senhaController,
                hint: 'Senha',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscureSenha,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureSenha
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF888888),
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureSenha = !_obscureSenha;
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Confirmar senha
              FindoTextField(
                controller: _confirmarSenhaController,
                hint: 'Confirmar senha',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscureConfirmar,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmar
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF888888),
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmar = !_obscureConfirmar;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Termos e condições
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _aceitouTermos,
                      onChanged: (value) {
                        setState(() {
                          _aceitouTermos = value ?? false;
                        });
                      },
                      activeColor: const Color(0xFF4CAF50),
                      checkColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF555555), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 13,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(text: 'Li e aceito os '),
                          TextSpan(
                            text: 'Termos de Uso',
                            style: TextStyle(
                              color: Color(0xFF4CAF50),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(text: '\ne '),
                          TextSpan(
                            text: 'Política de Privacidade',
                            style: TextStyle(
                              color: Color(0xFF4CAF50),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Criar conta button
              _isLoading 
                ? const CircularProgressIndicator(color: Color(0xFF4CAF50))
                : FindoButton(
                    label: 'Criar conta',
                    onPressed: _aceitouTermos ? () async {
                      final nome = _nomeController.text.trim();
                      final email = _emailController.text.trim();
                      final senha = _senhaController.text;
                      final confirmar = _confirmarSenhaController.text;

                      final messenger = ScaffoldMessenger.of(context);
                      final nav = Navigator.of(context);

                      if (nome.isEmpty || email.isEmpty || senha.isEmpty) {
                        messenger.showSnackBar(const SnackBar(content: Text('Preencha todos os campos')));
                        return;
                      }

                      if (senha != confirmar) {
                        messenger.showSnackBar(const SnackBar(content: Text('As senhas não coincidem')));
                        return;
                      }

                      setState(() => _isLoading = true);

                      try {
                        final repo = ref.read(userRepositoryProvider);
                        final user = User(
                          id: const Uuid().v4(),
                          name: nome,
                          email: email,
                          password: senha,
                        );
                        await repo.register(user);
                        
                        if (mounted) {
                          setState(() => _isLoading = false);
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Conta criada com sucesso!'),
                              backgroundColor: Color(0xFF4CAF50),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          nav.pop(); // Go back to login
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isLoading = false);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(e.toString().replaceAll('Exception: ', '')),
                              backgroundColor: const Color(0xFFFF5252),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    } : null,
                  ),

              const SizedBox(height: 24),

              // Login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Já tem uma conta? ',
                    style: TextStyle(
                      color: Color(0xFF888888),
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'Entrar',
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
