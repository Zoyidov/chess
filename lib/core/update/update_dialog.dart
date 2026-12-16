import 'package:flutter/material.dart';

import '../localization/online_strings.dart';
import '../state/app_settings.dart';
import 'app_update.dart';

/// Shows the update dialog. A required update can't be dismissed.
Future<void> showUpdateDialog(
  BuildContext context,
  UpdateInfo info,
  AppUpdateService service,
) {
  final OnlineStrings o = context.strings.online;
  final bool required = info.kind == UpdateKind.required;
  final String body = info.message.isNotEmpty
      ? info.message
      : required
      ? o.updateRequiredBody
      : o.updateBody(info.latestVersion);
  return showDialog<void>(
    context: context,
    barrierDismissible: !required,
    builder: (ctx) => PopScope(
      canPop: !required,
      child: AlertDialog(
        key: const ValueKey('update-dialog'),
        title: Text(required ? o.updateRequiredTitle : o.updateTitle),
        content: Text(body),
        actions: [
          if (!required)
            TextButton(
              key: const ValueKey('update-later'),
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(o.later),
            ),
          FilledButton(
            key: const ValueKey('update-now'),
            onPressed: () async {
              if (!required) Navigator.of(ctx).pop();
              await service.startUpdate(info);
            },
            child: Text(o.updateNow),
          ),
        ],
      ),
    ),
  );
}
