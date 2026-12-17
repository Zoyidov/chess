import 'package:flutter/material.dart';

import '../localization/online_strings.dart';
import '../state/app_settings.dart';
import '../widgets/brutalist_dialogs.dart';
import '../widgets/brutalist_icons.dart';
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
  return showBrutalistDialog<void>(
    context: context,
    barrierDismissible: !required,
    builder: (ctx) => PopScope(
      canPop: !required,
      child: BrutalistDialog(
        key: const ValueKey('update-dialog'),
        title: required ? o.updateRequiredTitle : o.updateTitle,
        message: body,
        glyph: BrutalGlyph.download,
        actions: [
          if (!required)
            DialogAction(
              key: const ValueKey('update-later'),
              onPressed: () => Navigator.of(ctx).pop(),
              label: o.later,
            ),
          DialogAction(
            key: const ValueKey('update-now'),
            primary: true,
            onPressed: () async {
              if (!required) Navigator.of(ctx).pop();
              await service.startUpdate(info);
            },
            label: o.updateNow,
          ),
        ],
      ),
    ),
  );
}
