import 'package:flutter/material.dart';

import '../state/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'brutalist_icons.dart';

/// Dialog box of the app: a thick frame on a hard shadow, a black title bar
/// with a glyph, and full-width buttons.
class BrutalistDialog extends StatelessWidget {
  const BrutalistDialog({
    super.key,
    required this.title,
    required this.glyph,
    this.message,
    this.child,
    this.actions = const <Widget>[],
    this.danger = false,
  });

  final String title;
  final BrutalGlyph glyph;
  final String? message;
  final Widget? child;
  final List<Widget> actions;

  /// Colours the glyph red for actions that can't be taken back.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final String? text = message;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          // Keeps the hard shadow inside the dialog's own space.
          margin: const EdgeInsets.only(right: 6, bottom: 6),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.strongBorder, width: 2),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: danger
                    ? p.negative
                    : (p.isDark ? p.textMuted : p.strongBorder),
                offset: const Offset(6, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: p.heroBackground,
                child: Row(
                  children: [
                    BrutalIconTile(
                      glyph,
                      size: 52,
                      fill: danger ? p.negative : p.heroTextPrimary,
                      color: danger ? p.heroTextPrimary : AppColors.jetBlack,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          title.toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(
                            size: 24,
                            color: p.heroTextPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
              if (text != null && text.isNotEmpty)
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 2),
                    child: Text(
                      text,
                      style: AppTypography.body(
                        size: 14,
                        height: 1.45,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ),
              if (child != null)
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 2),
                    child: child,
                  ),
                ),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      for (int i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(child: actions[i]),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A button of [BrutalistDialog]. Long labels wrap instead of being cut.
class DialogAction extends StatelessWidget {
  const DialogAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool primary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color fill = primary
        ? (danger ? p.negative : p.invertedFill)
        : p.surface;
    return Material(
      color: fill,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: primary ? fill : p.strongBorder,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 13,
              weight: 700,
              height: 1.2,
              color: primary
                  ? (danger ? AppColors.pureWhite : p.invertedText)
                  : p.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a [BrutalistDialog] with a short drop-in movement.
Future<T?> showBrutalistDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: const Color(0xA6000000),
  transitionDuration: const Duration(milliseconds: 220),
  pageBuilder: (ctx, _, _) => SafeArea(child: Builder(builder: builder)),
  transitionBuilder: (ctx, anim, _, child) {
    final Animation<double> a = CurvedAnimation(
      parent: anim,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  },
);

/// Asks a yes/no question. Closing the dialog counts as no.
Future<bool> confirmBrutalist(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required BrutalGlyph glyph,
  String? message,
  String? cancelLabel,
  bool danger = false,
  Key? dialogKey,
  Key confirmKey = const ValueKey('dialog-confirm'),
}) async {
  final String no = cancelLabel ?? context.strings.cancel;
  final bool? yes = await showBrutalistDialog<bool>(
    context: context,
    builder: (ctx) => BrutalistDialog(
      key: dialogKey,
      title: title,
      message: message,
      glyph: glyph,
      danger: danger,
      actions: [
        DialogAction(
          key: const ValueKey('dialog-cancel'),
          label: no,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        DialogAction(
          key: confirmKey,
          label: confirmLabel,
          primary: true,
          danger: danger,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Frame of every bottom sheet: thick top edge, grab bar, title and close.
class BrutalistSheet extends StatelessWidget {
  const BrutalistSheet({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.closeKey,
    this.canClose = true,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 20),
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final Key? closeKey;
  final bool canClose;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.strongBorder, width: 3)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(top: 10),
                color: p.strongBorder,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: AppTypography.display(
                        size: 26,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: closeKey ?? const ValueKey('sheet-close'),
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: canClose
                        ? (onClose ?? () => Navigator.of(context).pop())
                        : null,
                    icon: BrutalIcon(
                      BrutalGlyph.close,
                      size: 18,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

Future<T?> showBrutalistSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0xA6000000),
  elevation: 0,
  shape: const RoundedRectangleBorder(),
  constraints: BoxConstraints(
    maxWidth: 560,
    maxHeight: MediaQuery.sizeOf(context).height * 0.75,
  ),
  builder: builder,
);

/// One choice in a [showActionSheet].
class SheetAction {
  const SheetAction(
    this.glyph,
    this.label,
    this.onTap, {
    this.danger = false,
    this.key,
  });

  final BrutalGlyph glyph;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final Key? key;
}

/// Some labels are written in capitals for headings; in a list they would
/// shout next to the others.
String _sentence(String label) =>
    label.length > 1 && label == label.toUpperCase()
    ? label[0] + label.substring(1).toLowerCase()
    : label;

/// A sheet with a list of actions; it closes before the action runs.
Future<void> showActionSheet(
  BuildContext context, {
  required String title,
  required List<SheetAction> actions,
}) => showBrutalistSheet<void>(
  context: context,
  builder: (ctx) {
    final p = ctx.palette;
    return BrutalistSheet(
      title: title,
      child: SingleChildScrollView(
        child: Column(
          children: [
            for (final SheetAction a in actions)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: p.surface,
                  child: InkWell(
                    key: a.key,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      a.onTap();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: a.danger ? p.negative : p.strongBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          BrutalIconTile(
                            a.glyph,
                            size: 48,
                            fill: a.danger ? p.negative : null,
                            color: a.danger ? AppColors.pureWhite : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _sentence(a.label),
                              style: AppTypography.body(
                                size: 14,
                                weight: 600,
                                color: a.danger ? p.negative : p.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  },
);
