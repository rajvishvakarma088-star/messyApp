import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Track meals easily',
      'subtitle': 'Mark your morning and evening meal status in a single tap.',
      'lottieUrl':
          'https://assets5.lottiefiles.com/packages/lf20_5m13hgph.json',
      'emoji': '🍲',
    },
    {
      'title': 'Auto-calculate your bill',
      'subtitle':
          'Dynamic bill recalculations based on leaves and plan pricing.',
      'lottieUrl':
          'https://assets5.lottiefiles.com/packages/lf20_yzn8t3zp.json',
      'emoji': '🧾',
    },
    {
      'title': 'Apply leave in one tap',
      'subtitle':
          'Save money by requesting leaves. Deductions apply automatically.',
      'lottieUrl':
          'https://assets5.lottiefiles.com/packages/lf20_pep8sksw.json',
      'emoji': '🏖️',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(
                    'Skip',
                    style: AppTextStyles.caption(
                      context,
                      color: colors.yellowDark,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) {
                  setState(() {
                    _currentPage = value;
                  });
                },
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  final data = _onboardingData[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Lottie.network(
                            data['lottieUrl']!,
                            height: 250,
                            errorBuilder: (context, error, stackTrace) {
                              // High quality fallback illustration
                              return Center(
                                child: Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    color: colors.yellowLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      data['emoji']!,
                                      style: const TextStyle(fontSize: 72),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Text(
                          data['title']!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headingLarge(
                            context,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data['subtitle']!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium(
                            context,
                            color: colors.text2,
                          ),
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _onboardingData.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? colors.yellow
                        : colors.text3.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: AppButton(
                text: _currentPage == _onboardingData.length - 1
                    ? 'Get Started'
                    : 'Next',
                onPressed: () {
                  if (_currentPage == _onboardingData.length - 1) {
                    context.go('/login');
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
