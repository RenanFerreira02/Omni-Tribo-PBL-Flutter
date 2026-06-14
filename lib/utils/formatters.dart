extension XpFormatter on int {
  String toFormattedXp() {
    final s = toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}

extension BrlFormatter on double {
  String toBrlFormatted() => 'R\$ ${toStringAsFixed(2).replaceAll('.', ',')}';
}
