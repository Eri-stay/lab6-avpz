import '../models/criterion.dart';
import '../models/expert_group.dart';

class AppData {
  static List<Criterion> criteria = [
    Criterion(name: 'Точність управління та обчислень', weight: 0),
    Criterion(name: 'Ступінь стандартності інтерфейсів', weight: 0),
    Criterion(name: 'Функціональна повнота', weight: 0),
    Criterion(name: 'Стійкість до помилок', weight: 0),
    Criterion(name: 'Можливість розширення', weight: 0),
    Criterion(name: 'Зручність роботи', weight: 0),
    Criterion(name: 'Простота роботи', weight: 0),
    Criterion(name: 'Відповідність чинним стандартам', weight: 0),
    Criterion(name: 'Переносимість між ПЗ', weight: 0),
    Criterion(name: 'Зручність навчання', weight: 0),
  ];

  static List<ExpertGroup> experts = [
    ExpertGroup(
      id: 'industry',
      name: 'Експерт галузі',
      weight: 0.0,
      scores: List.filled(10, 0.0),
    ),
    ExpertGroup(
      id: 'usability',
      name: 'Експерт юзабіліті',
      weight: 0.0,
      scores: List.filled(10, 0.0),
    ),
    ExpertGroup(
      id: 'programming',
      name: 'Експерт з програмування',
      weight: 0.0,
      scores: List.filled(10, 0.0),
    ),
    ExpertGroup(
      id: 'users',
      name: 'Потенційні користувачі',
      weight: 0.0,
      scores: List.filled(10, 0.0),
    ),
  ];
}
