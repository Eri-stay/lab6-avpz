import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/criterion.dart';
import '../models/expert_group.dart';
import 'views/charts_view.dart';
import 'views/criteria_view.dart';
import 'views/results_view.dart';
import 'views/scores_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  List<Criterion> criteria = AppData.criteria;
  List<ExpertGroup> experts = AppData.experts;

  void onDataChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      CriteriaView(
        criteria: criteria,
        experts: experts,
        onDataChanged: onDataChanged,
      ),
      ScoresView(
        criteria: criteria,
        experts: experts,
        onDataChanged: onDataChanged,
      ),
      ResultsView(criteria: criteria, experts: experts),
      ChartsView(criteria: criteria, experts: experts),
    ];

    return Scaffold(
      body: Row(
        children: <Widget>[
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Icon(
                Icons.assessment_rounded,
                color: Colors.blueGrey.shade700,
                size: 32,
              ),
            ),
            destinations: const <NavigationRailDestination>[
              NavigationRailDestination(
                icon: Icon(Icons.rule_rounded),
                label: Text('Критерії'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.edit_note_rounded),
                label: Text('Оцінки'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.table_chart_rounded),
                label: Text('Результати'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.donut_large_rounded),
                label: Text('Діаграми'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
    );
  }
}
