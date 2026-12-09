import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

class ProjectIconDatasource {
  const ProjectIconDatasource();

  static const _androidDensities = [
    'xxxhdpi',
    'xxhdpi',
    'xhdpi',
    'hdpi',
    'mdpi',
  ];
  static const _rasterExtensions = ['.png', '.webp', '.jpg', '.jpeg'];
  static const _skippedLinuxFolders = {'flutter', 'build', 'ephemeral'};

  Future<List<String>> iconCandidates(String projectPath) async {
    return [
      for (final relative in [
        'icon.png',
        ..._linuxIcons(projectPath),
        ..._androidIcons(projectPath),
        ..._appIconSet(projectPath, p.join('macos', 'Runner')),
        ..._appIconSet(projectPath, p.join('ios', 'Runner')),
        p.join('web', 'icons', 'Icon-512.png'),
        p.join('web', 'icons', 'Icon-192.png'),
        p.join('web', 'favicon.png'),
        p.join('windows', 'runner', 'resources', 'app_icon.ico'),
      ])
        if (File(p.join(projectPath, relative)).existsSync()) relative,
    ];
  }

  Future<int?> iconSize(String projectPath, String relativePath) async {
    final file = File(p.join(projectPath, relativePath));

    return file.existsSync() ? file.lengthSync() : null;
  }

  Future<Uint8List> readIcon(String projectPath, String relativePath) {
    return File(p.join(projectPath, relativePath)).readAsBytes();
  }

  List<String> _linuxIcons(String projectPath) {
    final linux = Directory(p.join(projectPath, 'linux'));

    if (!linux.existsSync()) {
      return const [];
    }

    final images = <File>[];

    void scan(Directory directory) {
      for (final entity in directory.listSync(followLinks: false)) {
        final name = p.basename(entity.path);

        if (entity is Directory && !_skippedLinuxFolders.contains(name)) {
          scan(entity);
        } else if (entity is File &&
            _rasterExtensions.contains(p.extension(name).toLowerCase())) {
          images.add(entity);
        }
      }
    }

    scan(linux);

    int rank(File file) {
      final name = p.basenameWithoutExtension(file.path).toLowerCase();

      return name == 'app_icon'
          ? 0
          : name.contains('icon')
          ? 1
          : 2;
    }

    images.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));

      return byRank != 0 ? byRank : b.lengthSync().compareTo(a.lengthSync());
    });

    return [
      for (final image in images) p.relative(image.path, from: projectPath),
    ];
  }

  List<String> _androidIcons(String projectPath) {
    final main = p.join('android', 'app', 'src', 'main');
    final manifest = File(p.join(projectPath, main, 'AndroidManifest.xml'));
    final declared = manifest.existsSync()
        ? RegExp(
            r'android:icon="@(mipmap|drawable)/([\w.]+)"',
          ).firstMatch(manifest.readAsStringSync())
        : null;
    final folder = declared?.group(1) ?? 'mipmap';
    final name = declared?.group(2) ?? 'ic_launcher';

    return [
      for (final density in _androidDensities)
        for (final extension in _rasterExtensions)
          p.join(main, 'res', '$folder-$density', '$name$extension'),
    ];
  }

  List<String> _appIconSet(String projectPath, String runner) {
    final set = Directory(
      p.join(projectPath, runner, 'Assets.xcassets', 'AppIcon.appiconset'),
    );

    if (!set.existsSync()) {
      return const [];
    }

    final images =
        set
            .listSync()
            .whereType<File>()
            .where((file) => p.extension(file.path).toLowerCase() == '.png')
            .toList()
          ..sort((a, b) => b.lengthSync().compareTo(a.lengthSync()));

    return [
      for (final image in images) p.relative(image.path, from: projectPath),
    ];
  }
}
