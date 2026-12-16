import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/online_service.dart';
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

/// Apple sign-in is offered where Apple supports it without extra setup.
bool get _appleSupported =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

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

  Widget sso({bool phone = true}) => _SsoButtonsStack(
    onGoogle: busy ? null : () => signInWith((s) => s.signInWithGoogle()),
    onApple: _appleSupported && !busy
        ? () => signInWith((s) => s.signInWithApple())
        : null,
    showApple: _appleSupported,
    onPhone: phone && !busy
        ? () => openChild(const PhoneSignInScreen(returnAfterSignIn: true))
        : null,
  );
}

/// Slide 2 — Screen 4: Sign In (`SIGN IN`).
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

  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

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
                    const SizedBox(height: 18),
                    BrutalistTextField(
                      label: s.emailLabel,
                      hint: s.emailHint,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    BrutalistTextField(
                      label: s.passwordLabel,
                      hint: s.passwordHint,
                      controller: _passwordCtrl,
                      obscureText: true,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Text(
                          s.forgotPasswordLink,
                          style: AppTypography.body(
                            size: 12,
                            weight: 600,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    BrutalistButton(
                      key: const ValueKey('email-sign-in'),
                      label: s.signInTitle,
                      onPressed: busy
                          ? null
                          : () => signInWith(
                              (svc) => svc.signInWithEmail(
                                _emailCtrl.text,
                                _passwordCtrl.text,
                              ),
                            ),
                    ),
                    const SizedBox(height: 18),
                    _DividerWithLabel(label: s.orContinueWith),
                    const SizedBox(height: 14),
                    sso(),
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
                        const SizedBox(width: 14),
                        InkWell(
                          onTap: () => openChild(
                            const CreateAccountScreen(returnAfterSignIn: true),
                          ),
                          child: Text(
                            s.createAccountCta,
                            style: AppTypography.body(
                              size: 11,
                              weight: 700,
                              letterSpacing: 0.8,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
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

/// Slide 2 — Screen 5: Create Account (`CREATE ACCOUNT`).
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key, this.returnAfterSignIn = false});

  final bool returnAfterSignIn;

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen>
    with _AuthFlow<CreateAccountScreen> {
  @override
  bool get returnAfterSignIn => widget.returnAfterSignIn;

  Future<void> _create() async {
    final OnlineStrings o = context.strings.online;
    if (_nameCtrl.text.trim().isEmpty) {
      toast(o.nameRequired);
      return;
    }
    if (!_acceptedTerms) {
      toast(o.acceptTermsFirst);
      return;
    }
    await signInWith(
      (svc) => svc.signUpWithEmail(
        _nameCtrl.text,
        _emailCtrl.text,
        _passwordCtrl.text,
      ),
    );
  }

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _acceptedTerms = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.createAccountTitle,
                                style: AppTypography.display(
                                  size: 42,
                                  height: 0.94,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.createAccountSubtitle,
                                style: AppTypography.body(
                                  size: 12,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const SculptedChessPiece(
                          type: ChessPieceType.pawn,
                          side: PieceSide.white,
                          size: 96,
                          withPlinth: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    BrutalistTextField(
                      label: s.fullNameLabel,
                      hint: s.fullNameHint,
                      controller: _nameCtrl,
                    ),
                    const SizedBox(height: 12),
                    BrutalistTextField(
                      label: s.emailLabel,
                      hint: s.emailHint,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    BrutalistTextField(
                      label: s.passwordLabel,
                      hint: s.createPasswordHint,
                      controller: _passwordCtrl,
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () =>
                          setState(() => _acceptedTerms = !_acceptedTerms),
                      child: Row(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _acceptedTerms
                                  ? p.invertedFill
                                  : p.surface,
                              border: Border.all(
                                color: p.strongBorder,
                                width: 1,
                              ),
                            ),
                            child: _acceptedTerms
                                ? Icon(
                                    Icons.check,
                                    size: 13,
                                    color: p.invertedText,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: AppTypography.body(
                                  size: 11,
                                  color: p.textSecondary,
                                ),
                                children: [
                                  TextSpan(text: s.agreeTermsPrefix),
                                  TextSpan(
                                    text: s.termsOfService,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(text: s.andWord),
                                  TextSpan(
                                    text: s.privacyPolicy,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(text: s.agreeTermsSuffix),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BrutalistButton(
                      key: const ValueKey('create-account'),
                      label: s.createAccountCta,
                      onPressed: busy ? null : _create,
                    ),
                    const SizedBox(height: 16),
                    _DividerWithLabel(label: s.orContinueWith),
                    const SizedBox(height: 12),
                    sso(),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const ThreeSquareMark(squareSize: 6),
                        const SizedBox(width: 12),
                        Expanded(child: Container(height: 1, color: p.border)),
                        const SizedBox(width: 12),
                        Flexible(
                          flex: 4,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            child: Text.rich(
                              TextSpan(
                                style: AppTypography.body(
                                  size: 10.5,
                                  color: p.textSecondary,
                                ),
                                children: [
                                  TextSpan(text: s.alreadyHaveAccount),
                                  TextSpan(
                                    text: s.signInTitle,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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

/// Slide 2 — Screen 6: Forgot Password (`FORGOT PASSWORD?`).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with _AuthFlow<ForgotPasswordScreen> {
  @override
  bool get returnAfterSignIn => true;

  final TextEditingController _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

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
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.forgotPasswordTitle,
                                style: AppTypography.display(
                                  size: 42,
                                  height: 0.94,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.forgotPasswordSubtitle,
                                style: AppTypography.body(
                                  size: 12,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const SculptedChessPiece(
                          type: ChessPieceType.knight,
                          side: PieceSide.black,
                          size: 96,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    BrutalistTextField(
                      label: s.emailLabel,
                      hint: s.emailAddressHint,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    BrutalistButton(
                      label: s.sendResetLink,
                      onPressed: busy
                          ? null
                          : () async {
                              final bool ok = await run(
                                (svc) => svc.sendPasswordReset(_emailCtrl.text),
                              );
                              if (ok && mounted) toast(s.online.resetSent);
                            },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const ThreeSquareMark(squareSize: 6),
                        const SizedBox(width: 14),
                        Expanded(child: Container(height: 1, color: p.border)),
                        const SizedBox(width: 14),
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          child: Text.rich(
                            TextSpan(
                              style: AppTypography.body(
                                size: 11,
                                color: p.textSecondary,
                              ),
                              children: [
                                TextSpan(text: s.backToSignIn),
                                TextSpan(
                                  text: s.signInTitle,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const PerspectiveChessboardStrip(height: 68, fadeTop: false),
          ],
        ),
      ),
    );
  }
}

class _DividerWithLabel extends StatelessWidget {
  const _DividerWithLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: p.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: AppTypography.body(
              size: 10,
              weight: 600,
              letterSpacing: 1.0,
              color: p.textMuted,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: p.border)),
      ],
    );
  }
}

class _SsoButtonsStack extends StatelessWidget {
  const _SsoButtonsStack({
    required this.onGoogle,
    required this.onApple,
    required this.onPhone,
    this.showApple = true,
  });

  final VoidCallback? onGoogle;
  final VoidCallback? onApple;
  final VoidCallback? onPhone;
  final bool showApple;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Column(
      children: [
        BrutalistButton(
          key: const ValueKey('google-sign-in'),
          label: s.continueWithGoogle,
          outlined: true,
          showArrow: false,
          height: 44,
          leadingWidget: Text(
            'G',
            style: AppTypography.body(size: 15, weight: 700, color: p.info),
          ),
          onPressed: onGoogle,
        ),
        if (showApple) ...[
          const SizedBox(height: 10),
          BrutalistButton(
            label: s.continueWithApple,
            outlined: true,
            showArrow: false,
            height: 44,
            leadingWidget: Icon(Icons.apple, size: 18, color: p.textPrimary),
            onPressed: onApple,
          ),
        ],
        if (onPhone != null) ...[
          const SizedBox(height: 10),
          BrutalistButton(
            key: const ValueKey('phone-sign-in'),
            label: s.online.continueWithPhone,
            outlined: true,
            showArrow: false,
            height: 44,
            leadingWidget: Icon(
              Icons.phone_iphone,
              size: 17,
              color: p.textPrimary,
            ),
            onPressed: onPhone,
          ),
        ],
      ],
    );
  }
}

/// Sign-in with an SMS code.
class PhoneSignInScreen extends StatefulWidget {
  const PhoneSignInScreen({super.key, this.returnAfterSignIn = false});

  final bool returnAfterSignIn;

  @override
  State<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends State<PhoneSignInScreen>
    with _AuthFlow<PhoneSignInScreen> {
  final TextEditingController _phone = TextEditingController(text: '+998');
  final TextEditingController _code = TextEditingController();
  PhoneVerification? _verification;

  @override
  bool get returnAfterSignIn => widget.returnAfterSignIn;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _number => _phone.text.replaceAll(RegExp(r'[^0-9+]'), '');

  Future<void> _sendCode() async {
    PhoneVerification? v;
    final bool ok = await run((svc) async {
      v = await svc.startPhoneSignIn(_number);
    });
    if (!ok || !mounted) return;
    if (v!.completed) {
      done();
      return;
    }
    setState(() => _verification = v);
    toast(context.strings.online.codeSentTo(_number));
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
                      o.phoneSubtitle,
                      style: AppTypography.body(
                        size: 12.5,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    BrutalistTextField(
                      key: const ValueKey('phone-field'),
                      label: o.phoneLabel,
                      hint: o.phoneHint,
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 14),
                    if (_verification == null)
                      BrutalistButton(
                        key: const ValueKey('send-code'),
                        label: o.sendCode,
                        onPressed: busy ? null : _sendCode,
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
                        onPressed: busy ? null : _sendCode,
                        child: Text(o.sendCode),
                      ),
                    ],
                    if (busy) ...[
                      const SizedBox(height: 16),
                      const Center(child: CircularProgressIndicator()),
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
