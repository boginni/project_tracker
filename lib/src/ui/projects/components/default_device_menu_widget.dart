import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/device_entity.dart';

class DefaultDeviceMenuWidget extends StatelessWidget {
  const DefaultDeviceMenuWidget({
    super.key,
    required this.defaultDevice,
    required this.devices,
    required this.onOpen,
    required this.onSelected,
  });

  final String defaultDevice;
  final List<DeviceEntity>? devices;
  final VoidCallback onOpen;
  final ValueSetter<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final devices = this.devices;

    return MenuAnchor(
      onOpen: onOpen,
      menuChildren: [
        if (devices == null)
          MenuItemButton(
            leadingIcon: const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            child: Text(context.l10n.looking_for_devices),
          )
        else ...[
          if (devices.isEmpty)
            MenuItemButton(child: Text(context.l10n.no_devices_found)),

          for (final device in devices)
            MenuItemButton(
              leadingIcon: Icon(
                device.id == defaultDevice ? Icons.check : Icons.devices,
              ),
              onPressed: () => onSelected(device.id),
              child: Text('${device.name} (${device.id})'),
            ),
        ],
      ],
      builder: (context, menu, child) {
        return IconButton(
          tooltip: context.l10n.default_device_for_run_x(defaultDevice),
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.devices_outlined),
        );
      },
    );
  }
}
