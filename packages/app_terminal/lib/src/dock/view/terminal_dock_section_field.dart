import 'package:flutter/material.dart';
import '../dock_section_enum.dart';
import '../terminal_dock_labels_entity.dart';

class TerminalDockSectionField extends StatelessWidget {
  const TerminalDockSectionField({
    super.key,
    required this.section,
    required this.agentCount,
    required this.runCount,
    required this.onSelected,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final DockSectionEnum section;
  final int agentCount;
  final int runCount;
  final ValueSetter<DockSectionEnum> onSelected;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<DockSectionEnum>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
      ),
      segments: [
        ButtonSegment(
          value: DockSectionEnum.agents,
          icon: const Icon(Icons.smart_toy_outlined),
          label: Text(
            '${labels.agents} ($agentCount)',
          ),
        ),
        ButtonSegment(
          value: DockSectionEnum.runs,
          icon: const Icon(Icons.play_arrow),
          label: Text(
            '${labels.runs} ($runCount)',
          ),
        ),
      ],
      selected: {section},
      onSelectionChanged: (selected) => onSelected(selected.single),
    );
  }
}
