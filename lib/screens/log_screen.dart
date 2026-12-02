import 'package:flutter/material.dart';

import '../db.dart';
import '../logic.dart';
import '../models.dart';
import '../state.dart';
import '../utils.dart';
import 'warning_screen.dart';

/// Screen 1: write today's temperature and symptoms.
class LogScreen extends StatefulWidget {
  const LogScreen({super.key, this.onSaved});

  /// Called after a log is saved (the shell switches to the Timeline tab).
  final VoidCallback? onSaved;

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final _tempCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final Map<String, bool> _flags = {for (final d in allDefs) d.key: false};
  String? _tempError;
  int _feverDay = 0;
  bool _loading = true;

  DateTime get _today => dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tempCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final logs = await AppDatabase.instance.getLogs();
    final todayLog = await AppDatabase.instance.getLog(dateKey(_today));
    if (!mounted) return;
    setState(() {
      _feverDay = feverDayCount(logs, _today);
      if (todayLog != null) {
        _tempCtrl.text = todayLog.temperature.toStringAsFixed(1);
        _noteCtrl.text = todayLog.note;
        for (final d in allDefs) {
          _flags[d.key] = todayLog.flags[d.key]!;
        }
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    final temp = double.tryParse(_tempCtrl.text.trim().replaceAll(',', '.'));
    if (temp == null || temp < 34 || temp > 43) {
      setState(() => _tempError = 'Enter a temperature between 34 and 43 °C');
      return;
    }
    setState(() => _tempError = null);

    final log = DailyLog(
      date: dateKey(_today),
      temperature: temp,
      flags: Map.of(_flags),
      note: _noteCtrl.text.trim(),
    );
    await AppDatabase.instance.upsertLog(log);
    AppState.logsChanged.value++;
    await _load();
    if (!mounted) return;

    if (log.dangerSigns.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => WarningScreen(signs: log.dangerSigns)),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Today\'s log saved')));
    }
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Log symptoms')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: cs.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _feverDay > 0 ? 'Fever day $_feverDay' : 'No fever recorded',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(niceDate(_today)),
                      ],
                    ),
                  ),
                ),
                if (_feverDay >= 3)
                  Card(
                    color: Colors.amber.shade100,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Days 3 to 7 of a fever are the time when dengue can get serious. '
                        'Watch carefully for the warning signs below, even if the fever goes down.',
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _tempCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Fever (temperature)',
                    suffixText: '°C',
                    border: const OutlineInputBorder(),
                    errorText: _tempError,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Symptoms today', style: Theme.of(context).textTheme.titleMedium),
                for (final d in symptomDefs)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _flags[d.key],
                    title: Text(d.label),
                    onChanged: (v) => setState(() => _flags[d.key] = v ?? false),
                  ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                          const SizedBox(width: 8),
                          Text('Danger signs',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: Colors.red.shade800)),
                        ]),
                        for (final d in dangerDefs)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _flags[d.key],
                            title: Text(d.label),
                            onChanged: (v) => setState(() => _flags[d.key] = v ?? false),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Save Today\'s Log'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'DengueGuard gives advice only. It does not diagnose.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}
