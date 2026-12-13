import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/device_entity.dart';

class RunButtonWidget extends StatelessWidget {
  const RunButtonWidget({
    super.key,
    required this.projectDevice,
    required this.defaultDevice,
    required this.devices,
    required this.onRun,
    required this.onOpenDevices,
    required this.onDeviceSelected,
  });

  final String? projectDevice;
  final String defaultDevice;
  final List<DeviceEntity>? devices;
  final VoidCallback onRun;
  final VoidCallback onOpenDevices;
  final ValueSetter<String?> onDeviceSelected;

  @override
  Widget build(BuildContext context) {
    final devices = this.devices;
    final device = projectDevice ?? defaultDevice;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.tonalIcon(
          onPressed: onRun,
          icon: const Icon(Icons.play_arrow),
          label: Text(context.l10n.run_on_x(device)),
        ),
        MenuAnchor(
          onOpen: onOpenDevices,
          menuChildren: [
            MenuItemButton(
              leadingIcon: Icon(
                projectDevice == null ? Icons.check : Icons.settings,
              ),
              onPressed: () => onDeviceSelected(null),
              child: Text(context.l10n.default_device_x(defaultDevice)),
            ),
            if (devices == null)
              MenuItemButton(
                leadingIcon: const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                child: Text(context.l10n.looking_for_devices),
              )
            else
              for (final option in devices)
                MenuItemButton(
                  leadingIcon: Icon(
                    option.id == projectDevice ? Icons.check : Icons.devices,
                  ),
                  onPressed: () => onDeviceSelected(option.id),
                  child: Text('${option.name} (${option.id})'),
                ),
          ],
          builder: (context, menu, child) {
            return IconButton(
              tooltip: context.l10n.choose_device,
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.arrow_drop_down),
            );
          },
        ),
      ],
    );
  }
}
