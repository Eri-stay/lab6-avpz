import 'dart:math';
import '../models/criterion.dart';
import '../models/expert_group.dart';

class DataGenerator {
  static final _random = Random();

  static void generateCriteriaWeights(List<Criterion> criteria) {
    for (var criterion in criteria) {
      criterion.weight = (_random.nextInt(16) + 5).toDouble();
    }
  }

  static void generateExpertWeights(List<ExpertGroup> experts) {
    for (var expert in experts) {
      expert.weight = (_random.nextInt(10) + 1) / 10.0;
    }
  }

  static void generateExpertScores(
    List<ExpertGroup> experts,
    int criteriaCount,
  ) {
    for (var expert in experts) {
      for (int i = 0; i < criteriaCount; i++) {
        expert.scores[i] = (_random.nextInt(81) + 20).toDouble();
      }
    }
  }
}
