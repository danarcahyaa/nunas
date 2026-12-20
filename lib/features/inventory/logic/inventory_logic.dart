// Pure inventory pricing calculation rules.

/// Harga pokok rata-rata tertimbang, dibulatkan ke rupiah terdekat.
int newCost(int oldStock, int oldCost, int qty, int buyCost) {
  assert(qty > 0);
  return ((oldStock * oldCost + qty * buyCost) / (oldStock + qty)).round();
}
