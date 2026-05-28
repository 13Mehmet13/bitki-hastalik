import 'package:flutter/material.dart';
import '../../../core/services/plant_insight_service.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  final Set<String> _selected = {};
  static const options = [
    'Sarı lekeler',
    'Alt yaprakta küf',
    'Yaprak kıvrılması',
    'Beyaz toz',
    'Kuruma',
    'Kahverengi kenarlar',
  ];

  @override
  Widget build(BuildContext context) {
    final assessment = PlantInsightService.symptomAssessment(_selected);
    return Scaffold(
      appBar: AppBar(title: const Text('Hastalık Belirti Analizi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (s) => FilterChip(
                    label: Text(s),
                    selected: _selected.contains(s),
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _selected.add(s);
                        } else {
                          _selected.remove(s);
                        }
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                assessment,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
