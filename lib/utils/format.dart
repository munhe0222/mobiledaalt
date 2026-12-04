// Туслах функцууд

// 12000 -> 12,000₮
String mnt(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    buffer.write(s[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
  }
  return '${buffer.toString()}₮';
}

String twoDigits(int n) => n.toString().padLeft(2, '0');

// 2026.11.30 14:05
String formatDate(DateTime d) {
  return '${d.year}.${twoDigits(d.month)}.${twoDigits(d.day)} ${twoDigits(d.hour)}:${twoDigits(d.minute)}';
}
