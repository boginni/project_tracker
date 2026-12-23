import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/dto/models/wakatime_today_model.dart';

void main() {
  test(
    'given the raw json of today with a broken project '
    'when it becomes an entity '
    'then the total, categories and readable projects are kept',
    () {
      final today = const WakaTimeTodayModel({
        'data': {
          'grand_total': {'text': '5 hrs 24 mins', 'total_seconds': 19484.1},
          'categories': [
            {
              'name': 'AI Coding',
              'text': '3 hrs 20 mins',
              'total_seconds': 12054,
            },
          ],
          'projects': [
            {
              'name': 'smartpad',
              'text': '2 hrs 53 mins',
              'total_seconds': 10380,
            },
            'broken',
          ],
        },
      }).toEntity();

      expect(today.total.text, '5 hrs 24 mins');
      expect(today.categories.single.name, 'AI Coding');
      expect(today.categories.single.totalSeconds, 12054);
      expect(today.projects.single.name, 'smartpad');
    },
  );

  test(
    'given json without data '
    'when it becomes an entity '
    'then it is empty instead of failing',
    () {
      final today = const WakaTimeTodayModel({}).toEntity();

      expect(today.total.text, isEmpty);
      expect(today.projects, isEmpty);
    },
  );
}
