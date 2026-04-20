import 'package:flutter/material.dart';
import 'package:modern_divination_hub/app/theme/app_theme.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({
    super.key,
    required this.onGoogleSignInPressed,
    this.isLoading = false,
    this.errorMessage,
  });

  final Future<void> Function() onGoogleSignInPressed;
  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvasColor,
      body: Stack(
        children: [
          const _BackgroundDecorations(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 420,
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 120),
                          const Text(
                            'Fate Lab',
                            style: TextStyle(
                              fontFamily: 'Kanit',
                              fontSize: 62,
                              height: 1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.2,
                              color: AppTheme.textColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'พิสูจน์ศาสตร์แห่งโชคชะตา',
                            style: TextStyle(
                              fontFamily: 'Kanit',
                              fontSize: 10,
                              fontWeight: FontWeight.w300,
                              letterSpacing: 2.0,
                              color: AppTheme.subtleTextColor,
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              key: const Key('googleSignInButton'),
                              onPressed: isLoading ? null : onGoogleSignInPressed,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: const StadiumBorder(),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isLoading) ...[
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                  ] else ...[
                                    const _GoogleGlyph(),
                                    const SizedBox(width: 10),
                                  ],
                                  Text(
                                    isLoading
                                        ? 'Signing in...'
                                        : 'Sign in with Google',
                                    style: const TextStyle(
                                      fontFamily: 'Kanit',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Sign in failed: $errorMessage',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Kanit',
                                fontSize: 12,
                                color: Colors.red,
                              ),
                            ),
                          ],
                          const SizedBox(height: 48),
                          const Opacity(
                            opacity: 0.6,
                            child: Text(
                              'การเข้าใช้งานแสดงว่าคุณยอมรับ\nข้อกำหนดการใช้งาน และ นโยบายความเป็นส่วนตัว',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Kanit',
                                fontSize: 11,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.subtleTextColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 56),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: Stack(
        children: const [
          Align(
            alignment: Alignment.topLeft,
            child: Icon(Icons.circle, size: 8, color: Color(0xFFEA4335)),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Icon(Icons.circle, size: 8, color: Color(0xFF4285F4)),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Icon(Icons.circle, size: 8, color: Color(0xFFFBBC05)),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(Icons.circle, size: 8, color: Color(0xFF34A853)),
          ),
        ],
      ),
    );
  }
}

class _BackgroundDecorations extends StatelessWidget {
  const _BackgroundDecorations();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              right: -40,
              bottom: -40,
              child: Transform.rotate(
                angle: 0.2,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE2E2E2),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -20,
              bottom: -80,
              child: Transform.rotate(
                angle: -0.8,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE2E2E2).withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}