import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/data/auth_repository.dart';
import '../logic/inventory_logic.dart';

SupabaseClient get _db => Supabase.instance.client;

class Item {
  final String id, name, unit;
  final int sell, minStock, stock, cost;
  final String? barcode;

  const Item({
    required this.id,
    required this.name,
    required this.unit,
    required this.sell,
    required this.minStock,
    required this.stock,
    required this.cost,
    this.barcode,
  });

  Item.fromMap(Map m)
    : id = m['id'],
      name = m['name'],
      unit = m['unit'],
      sell = m['sell_price'],
      minStock = m['min_stock'],
      stock = m['stock'],
      cost = m['cost'],
      barcode = m['barcode'];

  bool get low => stock < minStock;
  bool get outOfStock => stock <= 0;
  bool get nearMinimum => !low && minStock > 0 && stock <= minStock + 2;
}

final itemsProvider = FutureProvider<List<Item>>((ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) return const [];
  final r = await _db
      .from('items')
      .select()
      .eq('user_id', user.id)
      .order('name');
  return r.map<Item>((e) => Item.fromMap(e)).toList();
}, retry: (_, _) => null);

Future<void> addItem(
  String name,
  String unit,
  int sell,
  int min,
  String? barcode, {
  int initialStock = 0,
  int initialCost = 0,
}) async {
  final userId = requireLoggedInUserId();
  final inserted = await _db
      .from('items')
      .insert({
        'user_id': userId,
        'name': name,
        'unit': unit,
        'sell_price': sell,
        'min_stock': min,
        'barcode': barcode,
      })
      .select('id')
      .single();
  if (initialStock > 0) {
    final createdId = inserted['id'] as String;
    try {
      await buy(createdId, initialStock, initialCost);
    } catch (_) {
      await deleteItem(createdId);
      rethrow;
    }
  }
}

Future<void> updateItem(
  String id,
  String name,
  String unit,
  int sell,
  int min,
  String? barcode,
) {
  final userId = requireLoggedInUserId();
  return _db
      .from('items')
      .update({
        'name': name,
        'unit': unit,
        'sell_price': sell,
        'min_stock': min,
        'barcode': barcode,
      })
      .eq('id', id)
      .eq('user_id', userId);
}

Future<void> deleteItem(String id) {
  final userId = requireLoggedInUserId();
  return _db.from('items').delete().eq('id', id).eq('user_id', userId);
}

Future<void> buy(String id, int qty, int unitCost) async {
  final userId = requireLoggedInUserId();
  final r = await _db
      .from('items')
      .select('stock,cost')
      .eq('id', id)
      .eq('user_id', userId)
      .single();
  final cost = newCost(r['stock'], r['cost'], qty, unitCost);
  await _db
      .from('items')
      .update({'stock': r['stock'] + qty, 'cost': cost})
      .eq('id', id)
      .eq('user_id', userId);
  await _db.from('purchases').insert({
    'user_id': userId,
    'item_id': id,
    'qty': qty,
    'unit_cost': unitCost,
  });
}
