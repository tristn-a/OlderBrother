import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'features/auth/account_view.dart';
import 'features/auth/settings_sheet.dart';
import 'features/courses/home_view.dart';
import 'features/progress/progress_view.dart';
import 'shared/pages/coming_soon_view.dart';

class NavigationExample extends StatefulWidget {
  const NavigationExample({super.key});

  @override
  State<NavigationExample> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationExample> {
  int _currentPageIndex = 0;

  static const List<Widget> _pages = [
    HomeView(),
    ComingSoonView(
      title: 'Completed Courses',
      subtitle:
          'Unsure what to fill this page with, dont really need a completed courses page as it displays on the home page. Filler for now',
      icon: Icons.emoji_events_rounded,
    ),
    ProgressView(),
    AccountView(),
  ];

  Widget _buildActiveIcon(IconData icon, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.5),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(icon, color: colorScheme.onPrimary),
    );
  }

  NavigationDestination _buildDestination({
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String label,
    required ColorScheme colorScheme,
  }) {
    return NavigationDestination(
      selectedIcon: _buildActiveIcon(activeIcon, colorScheme),
      icon: Icon(inactiveIcon),
      label: label,
    );
  }

  PreferredSizeWidget _buildTopBanner(ColorScheme colorScheme) { //Filter and sort pop up
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          border: Border(
            bottom: BorderSide(color: colorScheme.outlineVariant, width: 1),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 10.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Older Brother',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: colorScheme.onSurface,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 100),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: _currentPageIndex == 3
                      ? IconButton(
                          key: const ValueKey('settings_btn'),
                          onPressed: () {
                            final isLoggedIn =
                                FirebaseAuth.instance.currentUser != null;
                            SettingsBottomSheet.show(
                              context,
                              isLoggedIn: isLoggedIn,
                            );
                          },
                          icon: Icon(
                            Icons.settings_outlined,
                            color: colorScheme.onSurface,
                            size: 26,
                          ),
                          tooltip: 'Settings',
                        )
                      : const SizedBox(
                          key: ValueKey('empty_space'),
                          width: 48,
                          height: 48,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override // Nav bar
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBody: true,
      appBar: _buildTopBanner(colorScheme),
      body: IndexedStack(index: _currentPageIndex, children: _pages),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 68,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: Colors.transparent,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
              selectedIndex: _currentPageIndex,
              onDestinationSelected: (index) {
                setState(() => _currentPageIndex = index);
              },
              destinations: [
                _buildDestination(
                  activeIcon: Icons.home,
                  inactiveIcon: Icons.home_outlined,
                  label: 'Home',
                  colorScheme: colorScheme,
                ),
                _buildDestination(
                  activeIcon: Icons.emoji_events,
                  inactiveIcon: Icons.emoji_events_outlined,
                  label: 'Completed Courses',
                  colorScheme: colorScheme,
                ),
                _buildDestination(
                  activeIcon: Icons.bar_chart,
                  inactiveIcon: Icons.bar_chart_outlined,
                  label: 'Statistics',
                  colorScheme: colorScheme,
                ),
                _buildDestination(
                  activeIcon: Icons.account_circle,
                  inactiveIcon: Icons.account_circle_outlined,
                  label: 'Account',
                  colorScheme: colorScheme,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
