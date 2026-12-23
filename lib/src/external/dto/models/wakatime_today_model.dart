import '../../../domain/dto/entities/wakatime_duration_entity.dart';
import '../../../domain/dto/entities/wakatime_today_entity.dart';

class WakaTimeTodayModel {
  const WakaTimeTodayModel(this.json);

  final Map<String, dynamic> json;

  WakaTimeTodayEntity toEntity() {
    final data = json['data'];
    final summary = data is Map<String, dynamic> ? data : <String, dynamic>{};

    return WakaTimeTodayEntity(
      total: _durationOf(summary['grand_total'], name: ''),
      categories: _durationsOf(summary['categories']),
      projects: _durationsOf(summary['projects']),
    );
  }

  List<WakaTimeDurationEntity> _durationsOf(Object? json) {
    if (json is! List) return const [];

    return [
      for (final item in json)
        if (item is Map<String, dynamic>) _durationOf(item),
    ];
  }

  WakaTimeDurationEntity _durationOf(Object? json, {String? name}) {
    final item = json is Map<String, dynamic> ? json : <String, dynamic>{};
    final seconds = item['total_seconds'];

    return WakaTimeDurationEntity(
      name: name ?? (item['name'] as String? ?? ''),
      text: item['text'] as String? ?? '',
      totalSeconds: seconds is num ? seconds.toDouble() : 0,
    );
  }
}
