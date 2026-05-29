import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  /// 🔐 LOGIN
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// 📝 REGISTER
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> data, // 🔥 FIX AQUÍ
  }) {
    return supabase.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  /// 📧 RECUPERAR CONTRASEÑA
  Future<void> resetPassword(String email) {
    return supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: 'hogarya://reset-password',
    );
  }

  /// 🔒 ACTUALIZAR CONTRASEÑA
  Future<void> updatePassword(String password) {
    return supabase.auth.updateUser(
      UserAttributes(password: password),
    );
  }

  /// 🚪 LOGOUT
  Future<void> signOut() {
    return supabase.auth.signOut();
  }

  /// 👤 SESIÓN ACTUAL
  Session? get currentSession => supabase.auth.currentSession;

  /// 🔄 STREAM DE CAMBIOS DE AUTH (CLAVE PARA GO_ROUTER)
  Stream<AuthState> get authStateChanges =>
      supabase.auth.onAuthStateChange;
}