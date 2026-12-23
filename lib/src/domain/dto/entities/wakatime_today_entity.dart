import 'wakatime_duration_entity.dart';

class WakaTimeTodayEntity {
  const WakaTimeTodayEntity({
    required this.total,
    required this.categories,
    required this.projects,
  });

  final WakaTimeDurationEntity total;
  final List<WakaTimeDurationEntity> categories;
  final List<WakaTimeDurationEntity> projects;
}
