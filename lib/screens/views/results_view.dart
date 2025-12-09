import 'package:flutter/material.dart';
import '../../models/criterion.dart';
import '../../models/expert_group.dart';
import '../../utils/math_utils.dart';

class ResultsView extends StatelessWidget {
  final List<Criterion> criteria;
  final List<ExpertGroup> experts;

  const ResultsView({super.key, required this.criteria, required this.experts});

  @override
  Widget build(BuildContext context) {
    final generalized = MathUtils.calculateTotalAverage(experts);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Розрахунок узагальнених показників'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('№')),
                DataColumn(label: Text('Критерій')),
                DataColumn(label: Text('Галузь')),
                DataColumn(label: Text('Юзабіліті')),
                DataColumn(label: Text('Програмув.')),
                DataColumn(label: Text('Користувачі')),
                DataColumn(
                  label: Text(
                    'Узагальнені',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: List.generate(criteria.length, (i) {
                return DataRow(
                  cells: [
                    DataCell(Text("${i + 1}")),
                    DataCell(
                      SizedBox(width: 200, child: Text(criteria[i].name)),
                    ),
                    ...experts.map(
                      (e) => DataCell(Text(e.scores[i].toStringAsFixed(2))),
                    ),
                    DataCell(
                      Text(
                        generalized[i].toStringAsFixed(2),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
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
