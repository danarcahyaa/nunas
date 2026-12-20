// Pure cashier profit and stock-check rules.

/// Laba penjualan = (harga jual - harga pokok) x jumlah.
int saleProfit(int sellPrice, int cost, int qty) => (sellPrice - cost) * qty;

class InsufficientStock implements Exception {
  final int stock;

  InsufficientStock(this.stock);

  @override
  String toString() => 'Stok tidak cukup (tersisa $stock)';
}

/// Penjualan ditolak jika stok tidak cukup.
void checkStock(int stock, int qty) {
  if (qty > stock) throw InsufficientStock(stock);
}
