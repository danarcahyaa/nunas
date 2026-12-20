import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/data/auth_repository.dart';
import '../logic/cashier_logic.dart';

SupabaseClient get _db => Supabase.instance.client;

Future<void> sell(String id, int qty) async {
  final userId = requireLoggedInUserId();
  final r = await _db
      .from('items')
      .select('stock,cost,sell_price')
      .eq('id', id)
      .eq('user_id', userId)
      .single();
  checkStock(r['stock'], qty); // lempar InsufficientStock jika kurang
  await _db
      .from('items')
      .update({'stock': r['stock'] - qty})
      .eq('id', id)
      .eq('user_id', userId);
  await _db.from('sales').insert({
    'user_id': userId,
    'item_id': id,
    'qty': qty,
    'sell_price': r['sell_price'],
    'cost': r['cost'],
    'profit': saleProfit(r['sell_price'], r['cost'], qty),
  });
}

/// Memvalidasi semua stok keranjang terlebih dahulu sebelum menyimpan transaksi.
Future<void> sellCart(List<({String id, int qty})> lines) async {
  final userId = requireLoggedInUserId();
  final snapshots =
      <({String id, int qty, int stock, int cost, int sellPrice})>[];
  for (final line in lines) {
    final r = await _db
        .from('items')
        .select('stock,cost,sell_price')
        .eq('id', line.id)
        .eq('user_id', userId)
        .single();
    checkStock(r['stock'], line.qty);
    snapshots.add((
      id: line.id,
      qty: line.qty,
      stock: r['stock'] as int,
      cost: r['cost'] as int,
      sellPrice: r['sell_price'] as int,
    ));
  }
  for (final snap in snapshots) {
    await _db
        .from('items')
        .update({'stock': snap.stock - snap.qty})
        .eq('id', snap.id)
        .eq('user_id', userId);
    await _db.from('sales').insert({
      'user_id': userId,
      'item_id': snap.id,
      'qty': snap.qty,
      'sell_price': snap.sellPrice,
      'cost': snap.cost,
      'profit': saleProfit(snap.sellPrice, snap.cost, snap.qty),
    });
  }
}
