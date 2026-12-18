import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.icon,
    required this.orbitIcons,
  });

  final String title;
  final String body;
  final IconData icon;
  final List<IconData> orbitIcons;
}

const _pages = [
  // Screen 2
  _OnboardingPage(
    title: 'Discover New Places',
    body: 'Explore restaurants and cafés across Egypt – from Cairo and Alexandria to Hurghada and Sharm El Sheikh.',
    icon: Icons.travel_explore_rounded,
    orbitIcons: [Icons.location_city_rounded, Icons.beach_access_rounded, Icons.mosque_rounded],
  ),
  // Screen 3
  _OnboardingPage(
    title: 'Explore Before You Go',
    body: 'Browse photos, ratings, price ranges and full menus so you know exactly what to expect.',
    icon: Icons.photo_library_rounded,
    orbitIcons: [Icons.star_rounded, Icons.menu_book_rounded, Icons.payments_rounded],
  ),
  // Screen 4
  _OnboardingPage(
    title: 'Save Your Favorites',
    body: 'Tap the heart on any place to save it for your next outing with friends or family.',
    icon: Icons.favorite_rounded,
    orbitIcons: [Icons.bookmark_rounded, Icons.groups_rounded, Icons.local_cafe_rounded],
  ),
];

/// Screens 2–4: three onboarding pages, shown on first launch only.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isFirst => _index == 0;
  bool get _isLast => _index == _pages.length - 1;

  void _goTo(int page) => _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );

  Future<void> _finish() async {
    await context.read<UserProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Align(
                alignment: Alignment.centerRight,
                child: _isFirst
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextButton(onPressed: _finish, child: const Text('Skip')),
                      )
                    : null,
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _PageContent(page: _pages[i]),
              ),
            ),
            _PageIndicator(count: _pages.length, index: _index),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Row(
                children: [
                  if (!_isFirst) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _goTo(_index - 1),
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _isLast ? _finish : () => _goTo(_index + 1),
                      style: FilledButton.styleFrom(backgroundColor: scheme.primary),
                      child: Text(_isLast ? 'Get Started' : 'Next'),
                    ),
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

class _PageContent extends StatelessWidget {
  const _PageContent({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: _Illustration(page: page)),
          const SizedBox(height: 40),
          Text(page.title, style: text.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Text(
            page.body,
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Layered circles with a central icon and orbiting badges.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, c) {
          final s = c.maxWidth.clamp(0.0, 300.0);
          Widget badge(IconData icon, Color bg) => Container(
                width: s * 0.2,
                height: s * 0.2,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(s * 0.06),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepPlum.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.deepPlum, size: s * 0.1),
              );

          return Center(
            child: SizedBox(
              width: s,
              height: s,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.softPink),
                  ),
                  Container(
                    width: s * 0.74,
                    height: s * 0.74,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.dustyRose),
                  ),
                  Container(
                    width: s * 0.48,
                    height: s * 0.48,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.mutedPurple, AppColors.deepPlum],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(page.icon, size: s * 0.22, color: AppColors.warmCream),
                  ),
                  Positioned(top: s * 0.04, right: s * 0.1, child: badge(page.orbitIcons[0], AppColors.warmCream)),
                  Positioned(bottom: s * 0.12, left: s * 0.02, child: badge(page.orbitIcons[1], AppColors.lavender)),
                  Positioned(bottom: s * 0.02, right: s * 0.2, child: badge(page.orbitIcons[2], AppColors.warmCream)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Page ${index + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final active = i == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: active ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: active ? scheme.primary : scheme.outline.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          );
        }),
      ),
    );
  }
}
