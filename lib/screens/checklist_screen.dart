import 'package:flutter/material.dart';

import '../db.dart';
import '../notification_service.dart';
import '../utils.dart';

const checklistItems = [
  'Empty water from flower pots, plant saucers and vases',
  'Clean roof gutters and drains so water cannot collect',
  'Cover water tanks, barrels and buckets tightly',
  'Throw away or turn over tins, bottles, coconut shells and tyres that hold water',
  'Empty and wipe the tray behind the fridge and under the AC',
  'Change the water in pet bowls and bird baths',
  'Check bathrooms, toilet tanks and unused sinks for standing water',
  'Walk around the yard and nearby land for puddles and rubbish',
];

/// Screen 3: weekly home safety checklist + reminder switch.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  Set<int> _done = {};
  bool _reminder = false;
  bool _loading = true;

  String get _week => dateKey(weekStart(DateTime.now()));

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final done = await AppDatabase.instance.doneItems(_week);
    final r = await AppDatabase.instance.getSetting('weekly_reminder');
    if (!mounted) return;
    setState(() {
      _done = done;
      _reminder = r == '1';
      _loading = false;
    });
  }

  Future<void> _toggle(int i, bool v) async {
    await AppDatabase.instance.setItem(_week, i, v);
    setState(() => v ? _done.add(i) : _done.remove(i));
  }

  Future<void> _setReminder(bool v) async {
    if (v) {
      final ok = await NotificationService.requestPermission();
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please allow notifications to get reminders.')),
        );
        return;
      }
      try {
        await NotificationService.enableWeekly();
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not set the reminder.')));
        return;
      }
    } else {
      await NotificationService.disableWeekly();
    }
    await AppDatabase.instance.setSetting('weekly_reminder', v ? '1' : '0');
    if (!mounted) return;
    setState(() => _reminder = v);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _done.length / checklistItems.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Home checklist')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Week of ${niceDate(weekStart(DateTime.now()))}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress, minHeight: 10),
                const SizedBox(height: 4),
                Text('${_done.length} of ${checklistItems.length} done'),
                const SizedBox(height: 8),
                Card(
                  child: SwitchListTile(
                    title: const Text('Weekly reminder'),
                    subtitle: const Text('Get a reminder every week to check your home'),
                    value: _reminder,
                    onChanged: _setReminder,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < checklistItems.length; i++)
                  Card(
                    child: CheckboxListTile(
                      value: _done.contains(i),
                      title: Text(checklistItems[i]),
                      onChanged: (v) => _toggle(i, v ?? false),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Mosquitoes that spread dengue breed in clean standing water. '
                  'Check once a week. The list starts fresh every Monday.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}
