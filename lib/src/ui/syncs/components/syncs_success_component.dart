import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import 'sync_tile.dart';

class SyncsSuccessComponent extends StatelessWidget {
  const SyncsSuccessComponent({
    super.key,
    required this.syncs,
    required this.onTap,
  });

  final List<SyncDetailEntity> syncs;
  final ValueSetter<SyncDetailEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: syncs.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 8);
      },
      itemBuilder: (context, index) {
        final detail = syncs[index];

        return SyncTile(detail: detail, onTap: () => onTap(detail));
      },
    );
  }
}
