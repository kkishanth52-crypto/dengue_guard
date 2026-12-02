import 'constants.dart';
import 'models.dart';
import 'utils.dart';

/// Counts the fever days of the current fever episode.
///
/// A fever day = temperature >= [feverThreshold]. Fever days that are at most
/// 2 days apart belong to the same episode. If the last fever day is older
/// than yesterday, the episode is over and the result is 0.
int feverDayCount(List<DailyLog> logs, DateTime today) {
  final fever = logs
      .where((l) => l.temperature >= feverThreshold)
      .map((l) => parseKey(l.date))
      .toList()
    ..sort((a, b) => b.compareTo(a));
  if (fever.isEmpty) return 0;

  final t = dateOnly(today);
  if (t.difference(fever.first).inDays > 1) return 0;

  var start = fever.first;
  for (final d in fever.skip(1)) {
    if (start.difference(d).inDays <= 2) {
      start = d;
    } else {
      break;
    }
  }
  return t.difference(start).inDays + 1;
}
