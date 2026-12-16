import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/online_service.dart';
import '../../core/online/phone_number.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../shell/main_shell.dart';

/// Navigates into the main 5-tab application shell clearing auth stack.
void _enterMainApp(BuildContext context) {
  context.settings.setOnboarded(true);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const MainShell()),
    (route) => false,
  );
}

/// Shared by the sign-in screens: runs an account action, shows its error,
/// and leaves the screen when the player is signed in.
mixin _AuthFlow<T extends StatefulWidget> on State<T> {
  bool busy = false;

  /// True: go back to the screen that asked for sign-in.
  bool get returnAfterSignIn;

  void toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<bool> run(Future<void> Function(OnlineService svc) action) async {
    final OnlineService svc = OnlineScope.read(context);
    final OnlineStrings o = context.strings.online;
    if (!svc.isAvailable) {
      toast(o.offlineMode);
      return false;
    }
    if (busy) return false;
    setState(() => busy = true);
    try {
      await action(svc);
      return true;
    } on OnlineException catch (e) {
      if (mounted) toast(o.error(e.code));
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// After a successful sign-in.
  void done() {
    if (!mounted) return;
    if (returnAfterSignIn) {
      Navigator.of(context).pop(true);
    } else {
      _enterMainApp(context);
    }
  }

  Future<void> signInWith(Future<void> Function(OnlineService svc) a) async {
    if (await run(a)) done();
  }

  /// Opens a sub-screen (create account, phone); it pops `true` once the
  /// player is signed in.
  Future<void> openChild(Widget screen) async {
    final bool? ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => screen));
    if (ok == true) done();
  }

  /// Google, Apple (coming soon) and phone.
  Widget sso() => _SsoButtonsStack(
    onGoogle: busy ? null : () => signInWith((s) => s.signInWithGoogle()),
    onPhone: busy
        ? null
        : () => openChild(const PhoneSignInScreen(returnAfterSignIn: true)),
  );
}

/// Slide 2 — Screen 4: Sign In (`SIGN IN`). Google or a phone number;
/// Apple is coming soon.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.returnAfterSignIn = false});

  /// Opened from a screen that needs an account: go back there after.
  final bool returnAfterSignIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with _AuthFlow<SignInScreen> {
  @override
  bool get returnAfterSignIn => widget.returnAfterSignIn;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            const BrutalistTopBar(showDivider: false),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.signInTitle,
                                  style: AppTypography.display(
                                    size: 46,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  s.signInSubtitle,
                                  style: AppTypography.body(
                                    size: 12.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const SculptedChessPiece(
                          type: ChessPieceType.king,
                          side: PieceSide.black,
                          size: 96,
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    sso(),
                    if (busy) ...[
                      const SizedBox(height: 16),
                      const Center(child: CircularProgressIndicator()),
                    ],
                    if (!widget.returnAfterSignIn) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        key: const ValueKey('play-offline'),
                        onPressed: () => _enterMainApp(context),
                        child: Text(
                          s.online.playOffline,
                          style: AppTypography.body(
                            size: 12,
                            weight: 700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const ThreeSquareMark(squareSize: 6),
                        const SizedBox(width: 14),
                        Expanded(child: Container(height: 1, color: p.border)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SsoButtonsStack extends StatelessWidget {
  const _SsoButtonsStack({required this.onGoogle, required this.onPhone});

  final VoidCallback? onGoogle;
  final VoidCallback? onPhone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrutalistButton(
          key: const ValueKey('google-sign-in'),
          label: s.continueWithGoogle,
          outlined: true,
          showArrow: false,
          height: 48,
          leadingWidget: Text(
            'G',
            style: AppTypography.body(size: 15, weight: 700, color: p.info),
          ),
          onPressed: onGoogle,
        ),
        const SizedBox(height: 10),
        BrutalistButton(
          key: const ValueKey('phone-sign-in'),
          label: s.online.continueWithPhone,
          outlined: true,
          showArrow: false,
          height: 48,
          leadingWidget: Icon(
            Icons.phone_iphone,
            size: 17,
            color: p.textPrimary,
          ),
          onPressed: onPhone,
        ),
        const SizedBox(height: 10),
        const _AppleComingSoon(),
      ],
    );
  }
}

/// Apple sign-in, shown greyed out until it is ready.
class _AppleComingSoon extends StatelessWidget {
  const _AppleComingSoon();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Semantics(
      button: true,
      enabled: false,
      label: '${s.continueWithApple}, ${s.online.comingSoon}',
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('apple-coming-soon'),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(border: Border.all(color: p.border)),
          child: Row(
            children: [
              Icon(Icons.apple, size: 18, color: p.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.continueWithApple,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 12.5,
                    weight: 600,
                    color: p.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                color: p.border,
                child: Text(
                  s.online.comingSoon,
                  style: AppTypography.body(
                    size: 9,
                    weight: 700,
                    letterSpacing: 0.8,
                    color: p.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sign-in with a phone number: +998 and nine digits. Until SMS codes are
/// on ([kPhoneSmsCode]) the number signs in at once and the account stays
/// on this device; after that the screen asks for the code.
class PhoneSignInScreen extends StatefulWidget {
  const PhoneSignInScreen({super.key, this.returnAfterSignIn = false});

  final bool returnAfterSignIn;

  @override
  State<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends State<PhoneSignInScreen>
    with _AuthFlow<PhoneSignInScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  PhoneVerification? _verification;

  @override
  bool get returnAfterSignIn => widget.returnAfterSignIn;

  @override
  void initState() {
    super.initState();
    _phone.addListener(_onType);
  }

  @override
  void dispose() {
    _phone.removeListener(_onType);
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _onType() => setState(() {});

  /// `998XXXXXXXXX`, or null until nine digits are typed.
  String? get _digits => uzPhoneDigits(_phone.text);

  Future<void> _submit() async {
    final String? d = _digits;
    if (d == null) {
      toast(context.strings.online.error('invalid-phone-number'));
      return;
    }
    if (!kPhoneSmsCode) {
      await signInWith((svc) => svc.signInWithPhoneNumber('+$d'));
      return;
    }
    PhoneVerification? v;
    final bool ok = await run((svc) async {
      v = await svc.startPhoneSignIn('+$d');
    });
    if (!ok || !mounted) return;
    if (v!.completed) {
      done();
      return;
    }
    setState(() => _verification = v);
    toast(context.strings.online.codeSentTo(formatUzPhone(d)));
  }

  Future<void> _confirm() async {
    final PhoneVerification? v = _verification;
    if (v == null) return;
    if (await run((_) => v.confirm(_code.text))) done();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final bool ready = _digits != null;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            const BrutalistTopBar(showDivider: false),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      o.phoneTitle,
                      style: AppTypography.display(
                        size: 46,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kPhoneSmsCode ? o.phoneSubtitle : o.phoneSubtitleNoCode,
                      style: AppTypography.body(
                        size: 12.5,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      o.phoneLabel,
                      style: AppTypography.body(
                        size: 10,
                        weight: 700,
                        letterSpacing: 1.0,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _PhoneField(
                      controller: _phone,
                      enabled: !busy && _verification == null,
                      onSubmitted: ready && !busy ? _submit : null,
                    ),
                    const SizedBox(height: 14),
                    if (_verification == null)
                      BrutalistButton(
                        key: const ValueKey('phone-continue'),
                        label: kPhoneSmsCode ? o.sendCode : o.phoneSignInButton,
                        onPressed: busy || !ready ? null : _submit,
                      )
                    else ...[
                      BrutalistTextField(
                        key: const ValueKey('code-field'),
                        label: o.codeLabel,
                        hint: o.codeHint,
                        controller: _code,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 14),
                      BrutalistButton(
                        key: const ValueKey('confirm-code'),
                        label: o.confirmCode,
                        onPressed: busy ? null : _confirm,
                      ),
                      TextButton(
                        onPressed: busy ? null : _submit,
                        child: Text(o.sendCode),
                      ),
                    ],
                    if (busy) ...[
                      const SizedBox(height: 16),
                      const Center(child: CircularProgressIndicator()),
                    ],
                    if (!kPhoneSmsCode) ...[
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 15,
                            color: p.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              o.phoneDeviceNote,
                              key: const ValueKey('phone-device-note'),
                              style: AppTypography.body(
                                size: 11.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `+998` and a field that takes nine digits as `## ### ## ##`.
class _PhoneField extends StatelessWidget {
  const _PhoneField({
    required this.controller,
    required this.enabled,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final TextStyle big = AppTypography.body(
      size: 18,
      weight: 700,
      tabular: true,
      color: p.textPrimary,
    );
    return Container(
      height: 54,
      decoration: BoxDecoration(border: Border.all(color: p.strongBorder)),
      child: Row(
        children: [
          Container(
            width: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.invertedFill),
            child: Text(
              '+998',
              key: const ValueKey('phone-prefix'),
              style: big.copyWith(color: p.invertedText),
            ),
          ),
          Expanded(
            child: TextField(
              key: const ValueKey('phone-field'),
              controller: controller,
              enabled: enabled,
              autofocus: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: const <TextInputFormatter>[UzPhoneFormatter()],
              onSubmitted: (_) => onSubmitted?.call(),
              style: big,
              cursorColor: p.textPrimary,
              decoration: InputDecoration(
                // The container draws the frame. The theme sets each of these
                // borders, so `border` alone would not turn them off.
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                hintText: '90 123 45 67',
                hintStyle: big.copyWith(color: p.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
