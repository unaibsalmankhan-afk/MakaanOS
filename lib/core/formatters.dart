class PkrFormatter {
  static String compact(num amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 10000000) {
      return '${sign}Rs. ${(abs / 10000000).toStringAsFixed(2)} Cr';
    }
    if (abs >= 100000) {
      return '${sign}Rs. ${(abs / 100000).toStringAsFixed(2)} Lac';
    }
    return '${sign}Rs. ${withCommas(abs.round())}';
  }

  static String full(num amount) {
    final sign = amount < 0 ? '-' : '';
    return '${sign}Rs. ${withCommas(amount.abs().round())}';
  }

  static String withCommas(int number) {
    final str = number.toString();
    final buf = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      final remaining = str.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write(',');
      }
      buf.write(str[i]);
    }
    return buf.toString();
  }

  static String dateShort(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}
