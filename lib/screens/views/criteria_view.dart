import 'package:flutter/material.dart';
import '../../models/criterion.dart';
import '../../models/expert_group.dart';
import '../../utils/data_generator.dart';
import '../../widgets/number_input_cell.dart';

class CriteriaView extends StatefulWidget {
  final List<Criterion> criteria;
  final List<ExpertGroup> experts;
  final VoidCallback onDataChanged;

  const CriteriaView({
    super.key,
    required this.criteria,
    required this.experts,
    required this.onDataChanged,
  });

  @override
  State<CriteriaView> createState() => _CriteriaViewState();
}

class _CriteriaViewState extends State<CriteriaView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Налаштування вагових коефіцієнтів'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle(
                  "Вагові коефіцієнти критеріїв (Max: 20)",
                  onRandomize: () {
                    DataGenerator.generateCriteriaWeights(widget.criteria);
                    widget.onDataChanged();
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.criteria.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: Colors.grey.shade200),
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueGrey.shade50,
                          child: Text("${index + 1}"),
                        ),
                        title: Text(widget.criteria[index].name),
                        trailing: SizedBox(
                          width: 80,
                          child: NumberInputCell(
                            value: widget.criteria[index].weight,
                            max: 20,
                            isInteger: true,
                            onChanged: (val) {
                              widget.criteria[index].weight = val;
                              widget.onDataChanged();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 40),
                _buildSectionTitle(
                  "Вагові коефіцієнти експертів (Max: 1.0)",
                  onRandomize: () {
                    DataGenerator.generateExpertWeights(widget.experts);
                    widget.onDataChanged();
                  },
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 450,
                    childAspectRatio: 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: widget.experts.length,
                  itemBuilder: (context, index) {
                    final e = widget.experts[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          e.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: SizedBox(
                          width: 80,
                          child: NumberInputCell(
                            value: e.weight,
                            max: 1.0,
                            onChanged: (val) {
                              e.weight = val;
                              widget.onDataChanged();
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onRandomize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (onRandomize != null)
          TextButton.icon(
            icon: const Icon(Icons.casino_outlined, size: 18),
            label: const Text("Згенерувати"),
            onPressed: onRandomize,
          ),
      ],
    );
  }
}
