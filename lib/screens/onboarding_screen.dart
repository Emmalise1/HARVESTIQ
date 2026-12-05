import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/controls.dart';
import '../data/app_state.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _slides = [
    (icon: Icons.straighten_rounded, image: 'assets/images/field.jpg', key: 'slide1'),
    (icon: Icons.compare_arrows_rounded, image: 'assets/images/soil.jpg', key: 'slide2'),
    (icon: Icons.event_available_rounded, image: 'assets/images/farmer.jpg', key: 'slide3'),
  ];

  Future<void> _finish() async {
    final state = context.read<AppState>();
    await state.updateSettings(state.settings.copyWith(seenOnboarding: true));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, 0),
              child: Row(
                children: [
                  const BrandLogo(size: 34, showBackground: false),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    child: Text(strings.t('common.skip')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final imageHeight =
                          (constraints.maxHeight * 0.42).clamp(140.0, 240.0);
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.xl,
                          vertical: AppSpace.lg,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - AppSpace.lg * 2)
                                .clamp(0, double.infinity),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.xl),
                                child: SizedBox(
                                  height: imageHeight,
                                  width: double.infinity,
                                  child: Image.asset(
                                    slide.image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [AppColors.forest, AppColors.leaf],
                                        ),
                                      ),
                                      child: Icon(
                                        slide.icon,
                                        size: 64,
                                        color: AppColors.white.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpace.xxl),
                              Text(
                                strings.t('onboarding.${slide.key}.title'),
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpace.md),
                              Text(
                                strings.t('onboarding.${slide.key}.body'),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: AppColors.secondary,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          margin: const EdgeInsets.only(right: AppSpace.sm),
                          width: i == _index ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index ? AppColors.forest : AppColors.sage,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        '${_index + 1} / ${_slides.length}',
                        style: theme.textTheme.labelMedium?.copyWith(color: AppColors.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  PrimaryButton(
                    label: isLast ? strings.t('auth.signIn.action') : strings.t('common.next'),
                    icon: isLast ? Icons.arrow_forward_rounded : null,
                    onPressed: () {
                      if (isLast) {
                        _finish();
                        return;
                      }
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
