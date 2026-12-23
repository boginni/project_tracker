import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';

/// The Run menu's device card: the device its runs use, and a submenu to pick
/// another.
class RunDeviceCardWidget extends StatelessWidget {
  const RunDeviceCardWidget({
    super.key,
    required this.card,
    required this.width,
    required this.onOpenDevices,
    required this.onSelectDevice,
  });

  final OpenProjectStore card;
  final double width;
  final VoidCallback onOpenDevices;
  final ValueSetter<String> onSelectDevice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final device = card.runDevice;
    final devices = card.devices;
    final deviceName =
        devices?.where((entry) => entry.id == device).firstOrNull?.name ??
        device;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: SubmenuButton(
          onOpen: onOpenDevices,
          leadingIcon: const Icon(Icons.devices_outlined),
          menuChildren: [
            if (devices == null)
              MenuItemButton(child: Text(l10n.looking_for_devices))
            else if (devices.isEmpty)
              MenuItemButton(child: Text(l10n.no_devices_found))
            else
              for (final entry in devices)
                MenuItemButton(
                  onPressed: () => onSelectDevice(entry.id),
                  trailingIcon: entry.id == device
                      ? const Icon(Icons.check, size: 18)
                      : null,
                  child: Text('${entry.name} (${entry.id})'),
                ),
          ],
          child: SizedBox(
            width: width - 72,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.device,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  deviceName ?? l10n.looking_for_devices,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
