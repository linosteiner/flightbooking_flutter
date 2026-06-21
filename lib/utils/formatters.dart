String formatChf(dynamic rawPrice) {
  final double price = double.tryParse(rawPrice.toString()) ?? 0.0;
  final int cents = (price * 100).round() % 100;
  if (cents == 0) {
    return '${price.toInt()}.- CHF';
  } else {
    return '${price.toStringAsFixed(2)} CHF';
  }
}

DateTime parseTimestamp(dynamic ts) {
  if (ts is List) {
    return DateTime(
      (ts[0] as num).toInt(),
      (ts[1] as num).toInt(),
      (ts[2] as num).toInt(),
      ts.length > 3 ? (ts[3] as num).toInt() : 0,
      ts.length > 4 ? (ts[4] as num).toInt() : 0,
      ts.length > 5 ? (ts[5] as num).toInt() : 0,
    );
  }
  return DateTime.tryParse(ts.toString()) ?? DateTime(0);
}

String formatTimestamp(dynamic ts) {
  final dt = parseTimestamp(ts);
  if (dt.year == 0) return ts.toString();
  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final h = dt.hour.toString().padLeft(2, '0');
  final min = dt.minute.toString().padLeft(2, '0');
  return '$d.$m.${dt.year}, $h:$min';
}
