import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

const _androidDensities = [
  'xxxhdpi',
  'xxhdpi',
  'xhdpi',
  'hdpi',
  'mdpi',
];

const _rasterExtensions = ['.png', '.webp', '.jpg', '.jpeg'];

const _skippedLinuxFolders = {'flutter', 'build', 'ephemeral'};

class ProjectIconDatasource {
  const ProjectIconDatasource();

  Future<List<String>> iconCandidates(String projectPath) async {
    final candidates = [
      'icon.png',
      ...await _linuxIcons(projectPath),
      ...await _androidIcons(projectPath),
      ...await _appIconSet(projectPath, p.join('macos', 'Runner')),
      ...await _appIconSet(projectPath, p.join('ios', 'Runner')),
      p.join('web', 'icons', 'Icon-512.png'),
      p.join('web', 'icons', 'Icon-192.png'),
      p.join('web', 'favicon.png'),
      p.join('windows', 'runner', 'resources', 'app_icon.ico'),
    ];

    return [
      for (final relative in candidates)
        if (await File(p.join(projectPath, relative)).exists()) relative,
    ];
  }

  Future<int?> iconSize(String projectPath, String relativePath) async {
    final file = File(p.join(projectPath, relativePath));

    return await file.exists() ? await file.length() : null;
  }

  Future<Uint8List> readIcon(String projectPath, String relativePath) {
    return File(p.join(projectPath, relativePath)).readAsBytes();
  }

  /// Windows' .ico is left out: Flutter can't draw it.
  Future<Uint8List?> readFirstIcon(String projectPath) async {
    for (final relative in await iconCandidates(projectPath)) {
      if (p.extension(relative) != '.ico') {
        return readIcon(projectPath, relative);
      }
    }

    return null;
  }

  Future<List<String>> _linuxIcons(String projectPath) async {
    final linux = Directory(p.join(projectPath, 'linux'));

    if (await linux.exists() == false) {
      return const [];
    }

    final images = <File>[];

    Future<void> scan(Directory directory) async {
      await for (final entity in directory.list(followLinks: false)) {
        final name = p.basename(entity.path);

        if (entity is Directory &&
            _skippedLinuxFolders.contains(name) == false) {
          await scan(entity);
        } else if (entity is File &&
            _rasterExtensions.contains(p.extension(name).toLowerCase())) {
          images.add(entity);
        }
      }
    }

    await scan(linux);

    int rank(File file) {
      final name = p.basenameWithoutExtension(file.path).toLowerCase();

      if (name == 'app_icon') {
        return 0;
      }

      return name.contains('icon') ? 1 : 2;
    }

    final sizes = {
      for (final image in images) image.path: await image.length(),
    };

    images.sort((image, otherImage) {
      final byRank = rank(image).compareTo(rank(otherImage));

      return byRank != 0
          ? byRank
          : sizes[otherImage.path]!.compareTo(sizes[image.path]!);
    });

    return [
      for (final image in images) p.relative(image.path, from: projectPath),
    ];
  }

  Future<List<String>> _androidIcons(String projectPath) async {
    final main = p.join('android', 'app', 'src', 'main');
    final manifest = File(p.join(projectPath, main, 'AndroidManifest.xml'));
    final declared = await manifest.exists()
        ? RegExp(
            r'android:icon="@(mipmap|drawable)/([\w.]+)"',
          ).firstMatch(await manifest.readAsString())
        : null;
    final folder = declared?.group(1) ?? 'mipmap';
    final name = declared?.group(2) ?? 'ic_launcher';

    return [
      for (final density in _androidDensities)
        for (final extension in _rasterExtensions)
          p.join(main, 'res', '$folder-$density', '$name$extension'),
    ];
  }

  Future<List<String>> _appIconSet(String projectPath, String runner) async {
    final set = Directory(
      p.join(projectPath, runner, 'Assets.xcassets', 'AppIcon.appiconset'),
    );

    if (await set.exists() == false) {
      return const [];
    }

    final images = <File>[];

    await for (final entity in set.list()) {
      if (entity is File && p.extension(entity.path).toLowerCase() == '.png') {
        images.add(entity);
      }
    }

    final sizes = {
      for (final image in images) image.path: await image.length(),
    };

    images.sort((a, b) => sizes[b.path]!.compareTo(sizes[a.path]!));

    return [
      for (final image in images) p.relative(image.path, from: projectPath),
    ];
  }
}
