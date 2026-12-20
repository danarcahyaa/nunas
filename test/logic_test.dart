import 'package:flutter_test/flutter_test.dart';
import 'package:nunas/logic.dart';

void main() {
  test('harga pokok rata-rata tertimbang', () {
    expect(newCost(10, 1000, 10, 1200), 1100);
  });
  test('laba penjualan', () {
    expect(saleProfit(1500, 1100, 5), 2000);
  });
  test('penjualan ditolak jika stok kurang', () {
    expect(() => checkStock(3, 4), throwsA(isA<InsufficientStock>()));
    expect(() => checkStock(4, 4), returnsNormally);
  });
}
