import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppAuthUser {
  final String id;
  final String email;

  const AppAuthUser({required this.id, required this.email});

  factory AppAuthUser.fromSupabase(User user) {
    return AppAuthUser(
      id: user.id,
      email: user.email ?? '',
    );
  }
}

abstract class AuthRepository {
  AppAuthUser? get currentUser;
  Stream<AppAuthUser?> watchAuthChanges();
  Future<AppAuthUser> signIn({
    required String email,
    required String password,
  });
  Future<AppAuthUser> register({
    required String email,
    required String password,
  });
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  @override
  AppAuthUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return AppAuthUser.fromSupabase(user);
  }

  @override
  Stream<AppAuthUser?> watchAuthChanges() {
    return _auth.onAuthStateChange.map((event) {
      final user = event.session?.user ?? _auth.currentUser;
      if (user == null || user.isAnonymous) return null;
      return AppAuthUser.fromSupabase(user);
    });
  }

  @override
  Future<AppAuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final res = await _auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user == null || res.session == null) {
      throw const AuthException('Sesi login tidak ditemukan. Silakan coba lagi.');
    }
    return AppAuthUser.fromSupabase(user);
  }

  @override
  Future<AppAuthUser> register({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final res = await _auth.signUp(
      email: cleanEmail,
      password: password,
    );
    if (res.session != null && res.user != null) {
      return AppAuthUser.fromSupabase(res.user!);
    }
    // Jika confirm email dimatikan tetapi session belum terisi, coba login langsung.
    if (res.user != null) {
      return signIn(email: cleanEmail, password: password);
    }
    throw const AuthException('Pendaftaran gagal. Silakan coba lagi.');
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(),
);

final authChangesProvider = StreamProvider<AppAuthUser?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.watchAuthChanges();
});

/// Mengembalikan user yang sedang login (sinkron dari stream terbaru atau session awal).
final authUserProvider = Provider<AppAuthUser?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final asyncUser = ref.watch(authChangesProvider);
  return asyncUser.when(
    data: (user) => user,
    loading: () => repo.currentUser,
    error: (_, _) => repo.currentUser,
  );
});

/// Mengambil user ID yang sedang login untuk seluruh operasi CRUD.
String requireLoggedInUserId() {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null || user.isAnonymous) {
    throw StateError('Sesi belum login. Silakan masuk terlebih dahulu.');
  }
  return user.id;
}

String mapAuthErrorMessage(Object error) {
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (msg.contains('already registered') || msg.contains('user already exists')) {
      return 'Email sudah terdaftar. Silakan gunakan tab Masuk.';
    }
    if (msg.contains('password should be at least')) {
      return 'Password minimal 6 karakter.';
    }
    if (msg.contains('invalid email') || msg.contains('unable to validate email')) {
      return 'Format email tidak valid.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi di pengaturan Supabase.';
    }
    return error.message;
  }
  return 'Terjadi kendala autentikasi: $error';
}
