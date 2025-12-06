import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/common_widgets.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingContent> _contents = [
    _OnboardingContent(
      icon: Icons.camera_alt_outlined,
      title: 'Scan Any Room',
      subtitle: "Use your phone's camera to create a 3D model of any room in minutes",
    ),
    _OnboardingContent(
      icon: Icons.view_in_ar,
      title: 'Visualize in AR',
      subtitle: 'Place furniture in your space and see exactly how it looks before buying',
    ),
    _OnboardingContent(
      icon: Icons.auto_awesome,
      title: 'AI Design Assistant',
      subtitle: 'Get personalized recommendations from StyleSync, your AI interior designer',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _contents.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _buildPage(_contents[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.largePadding),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: _contents.length,
                    effect: const WormEffect(
                      dotWidth: 10,
                      dotHeight: 10,
                      activeDotColor: AppColors.primary,
                      dotColor: AppColors.grey300,
                    ),
                  ),
                  const SizedBox(height: 32),
                  GradientButton(
                    text: _currentPage == _contents.length - 1 ? 'Get Started' : 'Next',
                    onPressed: () {
                      if (_currentPage == _contents.length - 1) {
                        context.go('/login');
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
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

  Widget _buildPage(_OnboardingContent content) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.largePadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.primaryGradient),
              shape: BoxShape.circle,
            ),
            child: Icon(content.icon, size: 80, color: Colors.white),
          ),
          const SizedBox(height: 48),
          Text(
            content.title,
            style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            content.subtitle,
            style: context.textTheme.bodyLarge?.copyWith(color: AppColors.grey500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _OnboardingContent {
  final IconData icon;
  final String title;
  final String subtitle;
  _OnboardingContent({required this.icon, required this.title, required this.subtitle});
}
