import 'feature_consumer_entity.dart';
import 'feature_library_entity.dart';
import 'library_feature_entity.dart';

class FeatureMapEntity {
  const FeatureMapEntity({required this.libraries, required this.consumers});

  final List<FeatureLibraryEntity> libraries;
  final List<FeatureConsumerEntity> consumers;

  bool get isEmpty => libraries.isEmpty;

  Iterable<LibraryFeatureEntity> get features =>
      libraries.expand((library) => library.features);
}
