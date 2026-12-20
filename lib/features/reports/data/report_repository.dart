import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/data/auth_repository.dart';

SupabaseClient get _db => Supabase.instance.client;

/// Penjualan pada satu hari (tanggal lokal) milik user yang sedang login.
final reportProvider =
    FutureProvider.family<List<Map<String, dynamic>>, DateTime>(
  (ref, d) async {
    final user = ref.watch(authUserProvider);
    if (user == null) return const [];
    final s = DateTime(d.year, d.month, d.day);
    final r = await _db
        .from('sales')
        .select('qty,sell_price,cost,profit,created_at,items(name)')
        .eq('user_id', user.id)
        .gte('created_at', s.toUtc().toIso8601String())
        .lt(
          'created_at',
          s.add(const Duration(days: 1)).toUtc().toIso8601String(),
        )
        .order('created_at');
    return List<Map<String, dynamic>>.from(r);
  },
  retry: (_, _) => null,
);
