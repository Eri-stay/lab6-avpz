import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/calculation_result.dart';
import '../../models/criterion.dart';
import '../../models/expert_group.dart';
import '../../utils/math_utils.dart';
import '../../widgets/polar_chart.dart';

class ChartsView extends StatefulWidget {
  final List<Criterion> criteria;
  final List<ExpertGroup> experts;

  const ChartsView({super.key, required this.criteria, required this.experts});

  @override
  State<ChartsView> createState() => _ChartsViewState();
}

class _ChartsViewState extends State<ChartsView> {
  String _selectedChart = 'combined';

  List<double> _calculateAxisAngles() {
    final int n = widget.criteria.length;
    final double totalWeight = widget.criteria.fold(
      0,
      (sum, c) => sum + c.weight,
    );
    final List<double> angles = [];
    double currentAngle = -pi / 2;
    for (var criterion in widget.criteria) {
      final sectorAngle = (totalWeight > 0)
          ? (criterion.weight / totalWeight) * 2 * pi
          : (2 * pi / n);
      angles.add(currentAngle + sectorAngle / 2);
      currentAngle += sectorAngle;
    }
    return angles;
  }

  @override
  Widget build(BuildContext context) {
    final generalizedScores = MathUtils.calculateTotalAverage(widget.experts);
    final axisAngles = _calculateAxisAngles();

    String viewTitle;
    List<ChartData> datasets = [];
    late final CalculationResult displayMetrics;

    if (_selectedChart == 'combined') {
      viewTitle = "Комбінований графік";
      displayMetrics = MathUtils.calculateMetrics(
        generalizedScores,
        widget.criteria,
      );

      for (int i = 0; i < widget.experts.length; i++) {
        final expert = widget.experts[i];
        datasets.add(
          ChartData(
            values: expert.scores,
            color: Colors.primaries[i * 4 % Colors.primaries.length],
            label: expert.name,
          ),
        );
      }
    } else if (_selectedChart == 'summary') {
      viewTitle = "Узагальнені показники";
      displayMetrics = MathUtils.calculateMetrics(
        generalizedScores,
        widget.criteria,
      );
      datasets.add(
        ChartData(
          values: generalizedScores,
          color: Colors.purple,
          label: "Узагальнені",
        ),
      );
    } else {
      final expert = widget.experts.firstWhere((e) => e.id == _selectedChart);
      viewTitle = expert.name;
      displayMetrics = MathUtils.calculateMetrics(
        expert.scores,
        widget.criteria,
      );
      datasets.add(
        ChartData(
          values: expert.scores,
          color:
              Colors.primaries[widget.experts.indexWhere(
                    (e) => e.id == _selectedChart,
                  ) *
                  4 %
                  Colors.primaries.length],
          label: expert.name,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Візуалізація даних: $viewTitle'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildChartSelector(),
                      const SizedBox(height: 24),
                      _buildMetricsCard(
                        displayMetrics.areaS,
                        displayMetrics.qualityZ,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 450,
                        height: 450,
                        child: PolarChart(
                          datasets: datasets,
                          labels: List.generate(
                            widget.criteria.length,
                            (i) => "${i + 1}",
                          ),
                          angles: axisAngles,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _selectedChart == 'combined'
                          ? _buildCombinedLegend(datasets)
                          : _buildSingleLegend(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedChart,
            isExpanded: true,
            items: [
              const DropdownMenuItem(
                value: 'combined',
                child: Text("Комбінований графік"),
              ),
              const DropdownMenuItem(
                value: 'summary',
                child: Text("Зведені показники (Узагальнені)"),
              ),
              ...widget.experts.map(
                (e) => DropdownMenuItem(value: e.id, child: Text(e.name)),
              ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedChart = val);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsCard(double areaS, double qualityZ) {
    return Card(
      color: Colors.blueGrey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildMetricItem(
              "Площа багатокутника (S)",
              areaS.toStringAsFixed(2),
            ),
            const Divider(height: 20),
            _buildMetricItem(
              "Показник якості (z)",
              qualityZ.toStringAsFixed(4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSingleLegend() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Легенда критеріїв",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ...List.generate(
              widget.criteria.length,
              (i) => ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 12,
                  child: Text("${i + 1}", style: const TextStyle(fontSize: 10)),
                ),
                title: Text(
                  "${widget.criteria[i].name} (Вага: ${widget.criteria[i].weight})",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCombinedLegend(List<ChartData> datasets) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Легенда експертів",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ...datasets.map(
              (data) => ListTile(
                dense: true,
                leading: CircleAvatar(radius: 8, backgroundColor: data.color),
                title: Text(data.label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
