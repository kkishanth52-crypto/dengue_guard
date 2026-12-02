import 'package:dengue_guard/logic.dart';
import 'package:dengue_guard/models.dart';
import 'package:flutter_test/flutter_test.dart';

DailyLog log(String date, double temp, {Map<String, bool>? flags}) =>
    DailyLog(date: date, temperature: temp, flags: flags);

void main() {
  final today = DateTime.utc(2026, 11, 4);

  test('3 fever days in a row = fever day 3', () {
    final logs = [
      log('2026-11-02', 38.5),
      log('2026-11-03', 39.0),
      log('2026-11-04', 38.9),
    ];
    expect(feverDayCount(logs, today), 3);
  });

  test('no fever = 0', () {
    expect(feverDayCount([log('2026-11-04', 36.8)], today), 0);
    expect(feverDayCount([], today), 0);
  });

  test('old fever (more than 1 day ago) = episode finished', () {
    final logs = [log('2026-11-01', 38.5)];
    expect(feverDayCount(logs, today), 0);
  });

  test('big gap starts a new episode', () {
    final logs = [log('2026-11-01', 38.5), log('2026-11-04', 38.5)];
    expect(feverDayCount(logs, today), 1);
  });

  test('a missed day inside an episode still counts', () {
    final logs = [log('2026-11-02', 38.5), log('2026-11-04', 38.5)];
    expect(feverDayCount(logs, today), 3);
  });

  test('danger signs are detected', () {
    final l = log('2026-11-04', 39.0,
        flags: {'severe_stomach_pain': true, 'repeated_vomiting': true, 'headache': true});
    expect(l.dangerSigns, ['Severe stomach pain', 'Vomiting again and again']);
    expect(l.symptoms, ['Headache']);
  });

  test('normal symptoms alone are not danger signs', () {
    final l = log('2026-11-04', 38.2, flags: {'headache': true, 'body_pain': true, 'rash': true});
    expect(l.dangerSigns, isEmpty);
  });

  test('toMap / fromMap round trip', () {
    final l = log('2026-11-04', 39.1, flags: {'bleeding': true});
    final back = DailyLog.fromMap(l.toMap());
    expect(back.temperature, 39.1);
    expect(back.flags['bleeding'], true);
    expect(back.flags['rash'], false);
  });
}
