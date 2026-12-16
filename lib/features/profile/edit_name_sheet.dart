import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/chart_widgets.dart';
import '../stats/stats_widgets.dart';

/// Shortest and longest name a player may pick.
const int kNameMin = 2;
const int kNameMax = 24;

final RegExp _allowed = RegExp(
  r"^[\p{L}\p{M}\p{N} _.\-'‘’ʻʼ]+$",
  unicode: true,
);

/// Trims the name and folds runs of spaces into one.
String normalizeName(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Why [name] can't be saved, or null when it can.
String? nameProblem(OnlineStrings o, String name) {
  if (name.isEmpty) return o.nameRequired;
  if (name.characters.length < kNameMin) return o.nameTooShort(kNameMin);
  if (name.characters.length > kNameMax) return o.nameTooLong(kNameMax);
  if (!_allowed.hasMatch(name)) return o.nameBadChars;
  return null;
}

/// Lets the player change the name other players see.
///
/// The sheet owns its text controller and saves by itself, so nothing is
/// disposed while its closing animation still draws the field.
Future<void> showEditNameSheet(BuildContext context, PlayerProfile me) async {
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  final OnlineStrings o = context.strings.online;
  final bool? saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => EditNameSheet(current: me.displayName),
  );
  if (saved == true) {
    messenger?.showSnackBar(SnackBar(content: Text(o.nameSaved)));
  }
}

class EditNameSheet extends StatefulWidget {
  const EditNameSheet({super.key, required this.current});

  final String current;

  @override
  State<EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<EditNameSheet> {
  late final TextEditingController _ctrl = TextEditingController(
    text: widget.current,
  );
  final FocusNode _focus = FocusNode();
  bool _edited = false;
  bool _saving = false;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_changed);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_changed);
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {
      _edited = true;
      _serverError = null;
    });
  }

  String get _name => normalizeName(_ctrl.text);

  bool get _unchanged => _name == normalizeName(widget.current);

  Future<void> _save() async {
    final OnlineStrings o = context.strings.online;
    final String name = _name;
    if (_saving || nameProblem(o, name) != null) return;
    if (_unchanged) {
      setState(() => _serverError = o.nameUnchanged);
      return;
    }
    final OnlineService online = OnlineScope.read(context);
    _focus.unfocus();
    setState(() {
      _saving = true;
      _serverError = null;
    });
    try {
      await online.updateDisplayName(name).timeout(const Duration(seconds: 15));
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on OnlineException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverError = o.error(e.code);
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverError = o.error('network');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverError = o.error('unknown');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final OnlineStrings o = context.strings.online;
    final String name = _name;
    final String? problem = _edited ? nameProblem(o, name) : null;
    final String? error = problem ?? _serverError;
    final bool canSave =
        !_saving && nameProblem(o, name) == null && !_unchanged;
    final int count = name.characters.length;

    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Container(
          key: const ValueKey('edit-name-sheet'),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border(top: BorderSide(color: p.strongBorder, width: 1.5)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        o.editName.toUpperCase(),
                        style: AppTypography.display(
                          size: 22,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('close-name'),
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: Icon(Icons.close, color: p.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  o.editNameHint,
                  style: AppTypography.body(size: 12, color: p.textSecondary),
                ),
                const SizedBox(height: 16),
                _Preview(name: name.isEmpty ? widget.current : name),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        o.nameLabel,
                        style: AppTypography.body(
                          size: 11,
                          weight: 600,
                          letterSpacing: 0.8,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '$count/$kNameMax',
                      key: const ValueKey('name-count'),
                      style: AppTypography.body(
                        size: 11,
                        weight: 600,
                        color: count > kNameMax ? p.negative : p.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  key: const ValueKey('name-field'),
                  controller: _ctrl,
                  focusNode: _focus,
                  autofocus: true,
                  enabled: !_saving,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  style: AppTypography.body(size: 14, color: p.textPrimary),
                  decoration: InputDecoration(
                    hintText: o.namePlaceholder,
                    errorText: error == null ? null : '',
                    errorStyle: const TextStyle(height: 0, fontSize: 0),
                    prefixIcon: Icon(
                      Icons.person_outline,
                      size: 18,
                      color: p.textSecondary,
                    ),
                    suffixIcon: _ctrl.text.isEmpty || _saving
                        ? null
                        : IconButton(
                            key: const ValueKey('clear-name'),
                            tooltip: MaterialLocalizations.of(context)
                                .deleteButtonTooltip,
                            icon: Icon(
                              Icons.cancel,
                              size: 18,
                              color: p.textMuted,
                            ),
                            onPressed: _ctrl.clear,
                          ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.topCenter,
                  child: error == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 15,
                                color: p.negative,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  error,
                                  key: const ValueKey('name-error'),
                                  style: AppTypography.body(
                                    size: 12,
                                    color: p.negative,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SheetButton(
                        key: const ValueKey('cancel-name'),
                        label: o.cancel,
                        outlined: true,
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SheetButton(
                        key: const ValueKey('save-name'),
                        label: o.save,
                        busy: _saving,
                        onPressed: canSave ? _save : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surfaceSecondary,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          PlayerAvatar(initials: initialsOf(name), size: 40, inverted: true),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              key: const ValueKey('name-preview'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 16,
                weight: 700,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bool enabled = onPressed != null || busy;
    final Color fill = outlined ? Colors.transparent : p.invertedFill;
    final Color fg = outlined ? p.textPrimary : p.invertedText;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: fill,
        child: InkWell(
          onTap: busy ? null : onPressed,
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                color: outlined ? p.strongBorder : p.invertedFill,
              ),
            ),
            child: busy
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      key: const ValueKey('name-saving'),
                      strokeWidth: 2,
                      color: fg,
                    ),
                  )
                : Text(
                    label.toUpperCase(),
                    style: AppTypography.body(
                      size: 12,
                      weight: 600,
                      letterSpacing: 1.0,
                      color: fg,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
