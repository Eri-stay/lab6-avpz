import 'dart:math';
import '../models/calculation_result.dart';
import '../models/criterion.dart';
import '../models/expert_group.dart';

class MathUtils {
  static List<double> calculateTotalAverage(List<ExpertGroup> groups) {
    int criteriaCount = groups.isNotEmpty ? groups[0].scores.length : 0;
    if (criteriaCount == 0) return [];

    List<double> averages = List.filled(criteriaCount, 0.0);
    double totalExpertWeight = groups.fold(0, (sum, g) => sum + g.weight);

    for (int i = 0; i < criteriaCount; i++) {
      double sum = 0;
      for (var group in groups) {
        sum += group.scores[i] * group.weight;
      }
      averages[i] = totalExpertWeight > 0 ? sum / totalExpertWeight : 0;
    }
    return averages;
  }

  static CalculationResult calculateMetrics(
    List<double> scores,
    List<Criterion> criteria,
  ) {
    if (scores.isEmpty || criteria.isEmpty) {
      return CalculationResult(areaS: 0, qualityZ: 0);
    }

    const double maxScore = 100.0;
    final int n = criteria.length;
    final double totalWeight = criteria.fold(0, (sum, c) => sum + c.weight);

    final List<double> criteriaAngles = [];
    double currentAngle = -pi / 2;
    for (var criterion in criteria) {
      final sectorAngle = (totalWeight > 0)
          ? (criterion.weight / totalWeight) * 2 * pi
          : (2 * pi / n);
      criteriaAngles.add(currentAngle + sectorAngle / 2);
      currentAngle += sectorAngle;
    }

    final List<Point<double>> vertices = [];
    for (int i = 0; i < n; i++) {
      final r = scores[i];
      final theta = criteriaAngles[i];
      vertices.add(Point(r * cos(theta), r * sin(theta)));
    }

    double polygonArea = 0.0;
    for (int i = 0; i < n; i++) {
      final p1 = vertices[i];
      final p2 = vertices[(i + 1) % n];
      polygonArea += (p1.x * p2.y - p2.x * p1.y);
    }
    polygonArea = polygonArea.abs() / 2.0;

    final double circleArea = pi * pow(maxScore, 2);
    final double qualityZ = (circleArea > 0) ? polygonArea / circleArea : 0;

    return CalculationResult(areaS: polygonArea, qualityZ: qualityZ);
  }
}
