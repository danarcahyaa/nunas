// Pure daily sales report aggregation logic.

class DailyReportSummary {
  final int revenue;
  final int totalCost;
  final int profit;
  final int totalQty;
  final List<int> profitSeries;

  const DailyReportSummary({
    required this.revenue,
    required this.totalCost,
    required this.profit,
    required this.totalQty,
    required this.profitSeries,
  });
}

DailyReportSummary computeDailyReportSummary(List<Map<String, dynamic>> rows) {
  var revenue = 0;
  var totalCost = 0;
  var profit = 0;
  var totalQty = 0;
  final profitSeries = <int>[];

  for (final row in rows) {
    final qty = (row['qty'] as int?) ?? 0;
    final sellPrice = (row['sell_price'] as int?) ?? 0;
    final cost = (row['cost'] as int?) ?? 0;
    final lineProfit = (row['profit'] as int?) ?? 0;

    revenue += qty * sellPrice;
    totalCost += qty * cost;
    profit += lineProfit;
    totalQty += qty;
    profitSeries.add(lineProfit);
  }

  return DailyReportSummary(
    revenue: revenue,
    totalCost: totalCost,
    profit: profit,
    totalQty: totalQty,
    profitSeries: profitSeries,
  );
}
