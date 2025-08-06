class ReceiptData {
  final String vendor;
  final String date;
  final String time;
  final double total;
  final List<Map<String, dynamic>> items;

  ReceiptData({
    required this.vendor,
    required this.date,
    required this.time,
    required this.total,
    required this.items,
  });

  @override
  String toString() {
    return 'Vendor: $vendor\nDate: $date\nTime: $time\nTotal: $total\nItems: $items';
  }
}

ReceiptData parseReceipt(String ocrText) {
  final lines = ocrText
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  // 1. Vendor (first line, or first ALL CAPS line)
  String vendor = lines.firstWhere(
    (l) => l.contains('A.Ş.') || l.toUpperCase() == l,
    orElse: () => lines.isNotEmpty ? lines[0] : '',
  );

  // 2. Date & Time
  final dateReg = RegExp(r'(\d{2}[./-]\d{2}[./-]\d{2,4})');
  final timeReg = RegExp(r'(\d{2}:\d{2})');
  String date = lines.firstWhere((l) => l.contains('TARİH'), orElse: () => '');
  String time = lines.firstWhere((l) => l.contains('SAAT'), orElse: () => '');
  date = dateReg.firstMatch(date)?.group(1) ?? dateReg.firstMatch(ocrText)?.group(1) ?? '';
  time = timeReg.firstMatch(time)?.group(1) ?? timeReg.firstMatch(ocrText)?.group(1) ?? '';

  // 3. Total (look for TOPLAM or ÖDENECEK etc.)
  final totalReg = RegExp(r'TOPLAM[^\d]*([\d.,]+)');
  double total = 0.0;
  final totalLine = lines.firstWhere((l) => l.contains('TOPLAM'), orElse: () => '');
  final totalMatch = totalReg.firstMatch(totalLine);
  if (totalMatch != null) {
    total = double.tryParse(totalMatch.group(1)!.replaceAll(',', '.')) ?? 0.0;
  } else {
    // Fallback: find the largest number in the receipt
    final numReg = RegExp(r'([\d]+[.,][\d]{2})');
    final nums = numReg
        .allMatches(ocrText)
        .map((m) => double.tryParse(m.group(1)!.replaceAll(',', '.')) ?? 0)
        .toList();
    if (nums.isNotEmpty) {
      total = nums.reduce((a, b) => a > b ? a : b);
    }
  }

  // 4. Items (lines with '%' and a price at the end)
  final itemReg = RegExp(r'^(.+?)\s+%(\d{2})\s*[xX]?\d*\s*[\*]?\s*([\d.,]+)$');
  final items = lines
      .map((l) {
        final m = itemReg.firstMatch(l);
        if (m != null) {
          return {
            'name': m.group(1)!.trim(),
            'vat': m.group(2),
            'price': double.tryParse(m.group(3)!.replaceAll(',', '.')) ?? 0.0,
          };
        }
        return null;
      })
      .where((i) => i != null)
      .cast<Map<String, dynamic>>()
      .toList();

  return ReceiptData(
    vendor: vendor,
    date: date,
    time: time,
    total: total,
    items: items,
  );
}