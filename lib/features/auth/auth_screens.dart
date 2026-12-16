import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../shell/main_shell.dart';

/// Navigates into the main 5-tab application shell clearing auth stack.
void _enterMainApp(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const MainShell()),
    (route) => false,
  );
}

/// Slide 2 — Screen 4: Sign In (`SIGN IN`).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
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
                      label: s.signInTitle,
                      onPressed: () => _enterMainApp(context),
                    ),
                    const SizedBox(height: 18),
                    _DividerWithLabel(label: s.orContinueWith),
                    const SizedBox(height: 14),
                    _SsoButtonsStack(
                      onPressed: () => _enterMainApp(context),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const ThreeSquareMark(squareSize: 6),
                        const SizedBox(width: 14),
                        Expanded(child: Container(height: 1, color: p.border)),
                        const SizedBox(width: 14),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CreateAccountScreen(),
                              ),
                            );
                          },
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
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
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
                      onTap: () => setState(() => _acceptedTerms = !_acceptedTerms),
                      child: Row(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _acceptedTerms ? p.invertedFill : p.surface,
                              border: Border.all(color: p.strongBorder, width: 1),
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
                      label: s.createAccountCta,
                      onPressed: () => _enterMainApp(context),
                    ),
                    const SizedBox(height: 16),
                    _DividerWithLabel(label: s.orContinueWith),
                    const SizedBox(height: 12),
                    _SsoButtonsStack(
                      onPressed: () => _enterMainApp(context),
                    ),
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

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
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
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: p.invertedFill,
                            content: Text(
                              s.resetLinkSent,
                              style: AppTypography.body(
                                size: 12,
                                color: p.invertedText,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    _DividerWithLabel(label: s.or),
                    const SizedBox(height: 14),
                    _SsoButtonsStack(
                      onPressed: () => _enterMainApp(context),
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
  const _SsoButtonsStack({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Column(
      children: [
        BrutalistButton(
          label: s.continueWithGoogle,
          outlined: true,
          showArrow: false,
          height: 44,
          leadingWidget: Text(
            'G',
            style: AppTypography.body(
              size: 15,
              weight: 700,
              color: p.info,
            ),
          ),
          onPressed: onPressed,
        ),
        const SizedBox(height: 10),
        BrutalistButton(
          label: s.continueWithApple,
          outlined: true,
          showArrow: false,
          height: 44,
          leadingWidget: Icon(Icons.apple, size: 18, color: p.textPrimary),
          onPressed: onPressed,
        ),
        const SizedBox(height: 10),
        BrutalistButton(
          label: s.continueWithEmail,
          outlined: true,
          showArrow: false,
          height: 44,
          leadingWidget: Icon(Icons.mail_outline, size: 17, color: p.textPrimary),
          onPressed: onPressed,
        ),
      ],
    );
  }
}
