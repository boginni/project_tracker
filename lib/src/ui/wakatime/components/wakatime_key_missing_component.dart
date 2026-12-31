import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/wakatime_store.dart';

class WakaTimeKeyMissingComponent extends StatelessWidget {
  const WakaTimeKeyMissingComponent({
    super.key,
    required this.store,
    required this.onSave,
  });

  static const keyPage = 'https://wakatime.com/settings/api-key';

  static final _keyPattern = RegExp(
    r'^(waka_)?[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$',
  );

  final WakaTimeStore store;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: store.keyFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  l10n.add_your_wakatime_api_key,
                  style: textTheme.titleLarge,
                ),
                SelectableText(l10n.sign_in_and_copy_your_key_from_x(keyPage)),
                Text(l10n.paste_the_key_here_and_save_it),
                TextFormField(
                  controller: store.keyController,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  onFieldSubmitted: (_) => onSave(),
                  validator: (typedKey) {
                    return _keyPattern.hasMatch(typedKey?.trim() ?? '')
                        ? null
                        : l10n.this_is_not_a_wakatime_key;
                  },
                  decoration: InputDecoration(
                    labelText: l10n.api_key,
                    hintText: 'waka_…',
                    errorText: store.isKeyRefused
                        ? l10n.wakatime_refused_this_key
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    onPressed: store.isSavingKey ? null : onSave,
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
