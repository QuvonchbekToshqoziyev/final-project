import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';

/// Screen 2: Multi-slide onboarding introducing 5-minute slots, room finder, and AI prep.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  static const _slides = [
    (
      asset: 'assets/images/onboarding_slots.jpg',
      accent: AppTheme.emeraldSuccess,
      bgTint: Color(0xFFEAF7F1),
      title: '5-Minute Granular Slots',
      body:
          'No more 5–6 hour email waits. Pick a quick 5-minute check-in or combine consecutive blocks for 10, 15, or 20 minutes.',
    ),
    (
      asset: 'assets/images/onboarding_rooms.jpg',
      accent: AppTheme.amberWarning,
      bgTint: Color(0xFFFFF6E6),
      title: 'Find Rooms & Live Status',
      body:
          'See whether your professor is available, in a meeting, or away, plus exact building, floor, and wing directions.',
    ),
    (
      asset: 'assets/images/onboarding_ai.jpg',
      accent: AppTheme.indigoSoft,
      bgTint: Color(0xFFEEF0FF),
      title: 'AI Prep & Smart Reminders',
      body:
          'Draft a clear booking reason with Gemini AI and get 10-minute reminders so you never miss your slot.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;
    final currentSlide = _slides[_pageIndex];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.dark
                ? [
                    currentSlide.accent.withValues(alpha: 0.18),
                    Theme.of(context).colorScheme.surface,
                  ]
                : [currentSlide.bgTint, AppTheme.warmSurface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.goNamed(AppRoutes.setup),
                    child: const Text('Skip'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (index) => setState(() => _pageIndex = index),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  height: constraints.maxHeight < 420 ? 150 : 220,
                                  width: constraints.maxHeight < 420 ? 190 : 260,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: slide.accent.withValues(alpha: 0.16),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    slide.asset,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  slide.title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  slide.body,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _pageIndex == i ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _pageIndex == i ? AppTheme.navyPrimary : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (isLast) {
                        context.goNamed(AppRoutes.setup);
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Text(isLast ? 'Set Up My Student Profile' : 'Next'),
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
