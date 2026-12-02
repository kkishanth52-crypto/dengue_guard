import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants.dart';
import '../db.dart';
import '../logic.dart';
import '../models.dart';
import '../state.dart';
import '../utils.dart';
import '../widgets/temp_chart.dart';

/// Screen 2: fever day count, 7-day temperature chart and history.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  List<DailyLog> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    AppState.logsChanged.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    AppState.logsChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final logs = await AppDatabase.instance.getLogs();
    if (!mounted) return;
    setState(() {
      _logs = logs;
      _loading = false;
    });
  }

  Future<void> _delete(DailyLog log) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this log?'),
        content: Text(niceDate(parseKey(log.date))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await AppDatabase.instance.deleteLog(log.date);
      AppState.logsChanged.value++;
    }
  }

  Future<void> _callEmergency() async {
    try {
      await launchUrl(Uri(scheme: 'tel', path: emergencyNumber));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final feverDay = feverDayCount(_logs, today);

    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    final byDate = {for (final l in _logs) l.date: l};
    final temps = [for (final d in days) byDate[dateKey(d)]?.temperature];
    final labels = [for (final d in days) dayName(d)];

    final latest = _logs.isEmpty ? null : _logs.first;
    final latestDanger = latest != null && latest.dangerSigns.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Fever timeline')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (latestDanger)
                  Card(
                    color: Colors.red.shade700,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Danger signs on ${niceDate(parseKey(latest!.date))}',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(latest!.dangerSigns.join(', '),
                              style: const TextStyle(color: Colors.white)),
                          const SizedBox(height: 4),
                          const Text('Go to the hospital now.',
                              style:
                                  TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: _callEmergency,
                            style: FilledButton.styleFrom(
                                backgroundColor: Colors.white, foregroundColor: Colors.red.shade800),
                            icon: const Icon(Icons.call),
                            label: Text('Call Emergency ($emergencyNumber)'),
                          ),
                        ],
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Fever days',
                        value: feverDay > 0 ? '$feverDay' : '0',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Latest temp',
                        value: latest == null ? '-' : '${latest.temperature.toStringAsFixed(1)} °C',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Temperature, last 7 days',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TempChart(temps: temps, labels: labels),
                Text('Red line = fever (${feverThreshold.toStringAsFixed(0)} °C)',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                Text('History', style: Theme.of(context).textTheme.titleMedium),
                if (_logs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No logs yet. Add today\'s log in the Log tab.')),
                  ),
                for (final l in _logs)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        l.dangerSigns.isNotEmpty ? Icons.warning_amber_rounded : Icons.thermostat,
                        color: l.dangerSigns.isNotEmpty ? Colors.red.shade700 : null,
                      ),
                      title: Text(
                          '${niceDate(parseKey(l.date))}  -  ${l.temperature.toStringAsFixed(1)} °C'),
                      subtitle: Text([
                        ...l.symptoms,
                        ...l.dangerSigns,
                      ].isEmpty
                          ? 'No symptoms'
                          : [...l.symptoms, ...l.dangerSigns].join(', ')),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(l),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
