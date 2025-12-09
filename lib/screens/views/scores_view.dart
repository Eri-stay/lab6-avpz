import 'package:flutter/material.dart';
import '../../models/criterion.dart';
import '../../models/expert_group.dart';
import '../../utils/data_generator.dart';
import '../../widgets/number_input_cell.dart';

class ScoresView extends StatefulWidget {
  final List<Criterion> criteria;
  final List<ExpertGroup> experts;
  final VoidCallback onDataChanged;

  const ScoresView({
    super.key,
    required this.criteria,
    required this.experts,
    required this.onDataChanged,
  });

  @override
  State<ScoresView> createState() => _ScoresViewState();
}

class _ScoresViewState extends State<ScoresView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Матриця оцінок експертів'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: TextButton.icon(
              icon: const Icon(Icons.casino_outlined, size: 18),
              label: const Text("Згенерувати оцінки"),
              onPressed: () {
                DataGenerator.generateExpertScores(
                  widget.experts,
                  widget.criteria.length,
                );
                widget.onDataChanged();
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                const DataColumn(
                  label: Text(
                    'Критерій',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
                ...widget.experts
                    .map((e) => DataColumn(label: Text(e.name)))
                    .toList(),
              ],
              rows: List.generate(widget.criteria.length, (idx) {
                return DataRow(
                  cells: [
                    DataCell(Text(widget.criteria[idx].name)),
                    ...List.generate(widget.experts.length, (expIdx) {
                      return DataCell(
                        SizedBox(
                          width: 80,
                          child: NumberInputCell(
                            value: widget.experts[expIdx].scores[idx],
                            max: 100,
                            onChanged: (val) {
                              widget.experts[expIdx].scores[idx] = val;
                              widget.onDataChanged();
                            },
                          ),
                        ),
                      );
                    }),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
