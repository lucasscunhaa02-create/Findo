import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final userNameProvider = StateProvider<String>((ref) {
  return 'Usuário'; // Valor inicial
});

/// ID do usuário logado. Null = nenhum usuário logado.
final currentUserIdProvider = StateProvider<String?>((ref) => null);
