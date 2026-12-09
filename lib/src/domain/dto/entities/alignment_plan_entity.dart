import 'alignment_detail_entity.dart';
import 'harness_setup_entity.dart';

class AlignmentPlanEntity {
  final List<HarnessSetupEntity> setups;
  final AlignmentDetailEntity detail;

  const AlignmentPlanEntity({required this.setups, required this.detail});
}
