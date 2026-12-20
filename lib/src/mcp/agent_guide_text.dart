/// What every agent reads when it connects: the server's purpose and when to call it.
const agentInstructionsText = '''
Knows the user's projects and what they share: the harness layers each project's CLAUDE.md
comes from, the libraries of shared packages (feature_lib, feature_support_lib, music_lib…)
and which projects use each package. Call get_guide once before writing anything that could
be shared, adding a dependency on a shared package, or changing one.
''';

/// The long guide, answered by get_guide.
const agentGuideText = '''
# The user's projects and what they share

## Projects and their harness
- Every tracked project has its own CLAUDE.md, the only rules that apply inside it. It stands
  alone: follow it, never the layers it came from.
- Harness layers (at most three): a setup (a template project such as app_template; its
  CLAUDE.md is the main harness and new projects are copied from it) → an optional group (a
  layer shared by related projects, such as music) → the project. list_projects shows them.
- Only the Project Tracker's harness skills change several projects' harness at once. Don't
  copy a rule from one project's CLAUDE.md into another's.

## Libraries and their packages
- A library is a tracked project whose packages/ other projects use by path
  (`path: ../feature_lib/packages/feature_git`). list_features lists every library, its
  packages with their description and version, and the projects using each.
- Before writing something reusable (auth, settings, git, file pickers, routing, Result and
  Failure, a design-system piece…), look for a package that already does it and use it by
  path instead of writing a copy.
- A shared package is changed in its own repository, following that repository's CLAUDE.md,
  never from a project that uses it. If you work elsewhere and the package lacks something,
  say what is missing instead of changing it; leave a `// REFACTOR:` note where a workaround
  had to go.
- When a package's API changes, its CHANGELOG.md names the change and every project in its
  usedBy list must still analyze cleanly (`dart analyze`, `flutter analyze`).
- Packages never import an app or another package's lib/src.

## Tools
- list_projects: setups, groups and projects, with their folders and CLAUDE.md paths.
- get_project: one project: its folder, its layers, the packages it uses and the ones it ships.
- list_features: every library's packages and who uses them.
''';
