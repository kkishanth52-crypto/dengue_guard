const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Strips the time part (UTC avoids daylight-saving surprises).
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

String dateKey(DateTime d) {
  final x = dateOnly(d);
  return '${x.year}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
}

DateTime parseKey(String k) {
  final p = k.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// e.g. "Wed, 4 Nov"
String niceDate(DateTime d) {
  final x = dateOnly(d);
  return '${_days[x.weekday - 1]}, ${x.day} ${_months[x.month - 1]}';
}

String dayName(DateTime d) => _days[dateOnly(d).weekday - 1];

/// Monday of the week that contains [d].
DateTime weekStart(DateTime d) {
  final x = dateOnly(d);
  return x.subtract(Duration(days: x.weekday - 1));
}
