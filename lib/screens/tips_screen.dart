import 'package:flutter/material.dart';

class _Tip {
  const _Tip(this.icon, this.title, this.lines);
  final IconData icon;
  final String title;
  final List<String> lines;
}

const _tips = [
  _Tip(Icons.bed, 'Rest', [
    'Stay at home and rest as much as possible.',
    'Do not go to school or work while you have a fever.',
  ]),
  _Tip(Icons.local_drink, 'Drink plenty of fluids', [
    'Drink water, oral rehydration solution (ORS), king coconut water, rice kanji and soups.',
    'Drink small amounts often. Pass urine at least every 6 hours.',
  ]),
  _Tip(Icons.medication, 'Fever and pain medicine', [
    'Paracetamol can be used for fever and pain, as the label or the doctor says.',
    'Do NOT take aspirin, ibuprofen, diclofenac or other similar pain medicines. They can cause bleeding.',
    'Do not take any medicine or herbal mixture without asking a doctor.',
  ]),
  _Tip(Icons.shield, 'Stay under a mosquito net', [
    'Sleep under a net or use a repellent so the sick person does not infect more mosquitoes.',
  ]),
  _Tip(Icons.local_hospital, 'When to see a doctor', [
    'See a doctor if the fever lasts more than 2 days, or if a child, elderly person or pregnant woman has a fever.',
    'Go to the hospital NOW if you have: severe stomach pain, vomiting again and again, bleeding, '
        'very high tiredness or restlessness, fast breathing, or cold and clammy skin.',
    'The danger often starts around day 3 to 7, when the fever goes down. Do not relax too early.',
  ]),
];

/// Screen 4: simple tips.
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dengue tips')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final t in _tips)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(t.icon, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 10),
                      Text(t.title, style: Theme.of(context).textTheme.titleMedium),
                    ]),
                    const SizedBox(height: 8),
                    for (final line in t.lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  '),
                            Expanded(child: Text(line)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Text(
            'DengueGuard gives general advice only. It does not diagnose or replace a doctor.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
