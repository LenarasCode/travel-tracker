import 'package:supabase_flutter/supabase_flutter.dart';

/// Анонимная авторизация для учебного проекта (без регистрации).
class AuthService {
  AuthService(this._client);

  final SupabaseClient _client;

  Future<void> ensureSignedIn() async {
    final session = _client.auth.currentSession;
    if (session != null) return;

    final res = await _client.auth.signInAnonymously();
    if (res.session == null) {
      throw AuthException('Не удалось войти анонимно. Включите Anonymous в Supabase.');
    }
  }

  String? get currentUserId => _client.auth.currentUser?.id;
}
