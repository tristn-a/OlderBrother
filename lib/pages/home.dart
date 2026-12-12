import 'package:flutter/material.dart';
import 'coming_soon_view.dart';
import 'settings_sheet.dart';
import 'home_view.dart';
import 'account_view.dart';

class NavigationExample extends StatefulWidget {
  const NavigationExample({super.key});

  @override
  State<NavigationExample> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationExample> {
  int currentPageIndex = 0;

//Track auth state here, swap with firebase/supabase stream when can)
  bool isLoggedIn = false;

  final List<Widget> _pages = [
    const HomeView(), // Index 0
    const ComingSoonView(
      title: 'Completed Courses',
      subtitle: 'Track your finished lessons here soon!',
      icon: Icons.emoji_events_rounded,
    ), // Index 1, replace with same code as Home Page to get rid of coming soon
    const ComingSoonView(
      title: 'Leaderboards?',
      subtitle: 'Filler, not enough content for leaderboards, but 4 icon nav bar looks good compared to 3, friends? messages with friends?',
      icon: Icons.bar_chart_rounded,
    ), // Index 2, replace with same code as Home Page to get rid of coming soon
    const AccountView(), // Index 3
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
      child: Icon(
        icon,
        color: colorScheme.onPrimary,
      ),
    );
  }

  //Top Banner
  PreferredSizeWidget _buildTopBanner(ColorScheme colorScheme) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                //App Title here, replace with image here if needed
                const Text(
                  "Older Brother",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Colors.black87,
                  ),
                ),

                //Settings Icon in account tab
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 100),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: currentPageIndex == 3
                      ? IconButton(
                          key: const ValueKey('settings_btn'),
                          onPressed: () {
                            SettingsBottomSheet.show(
                              context,
                              isLoggedIn: isLoggedIn,
                            );
                          },
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.black87,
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBody: true,
      appBar: _buildTopBanner(colorScheme),
      body: IndexedStack(
        index: currentPageIndex,
        children: _pages,
      ),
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
              selectedIndex: currentPageIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  currentPageIndex = index;
                });
              },
              destinations: <Widget>[
                NavigationDestination(
                  selectedIcon: _buildActiveIcon(Icons.home, colorScheme),
                  icon: const Icon(Icons.home_outlined),
                  label: 'Home',
                ),
                NavigationDestination(
                  selectedIcon: _buildActiveIcon(Icons.emoji_events, colorScheme),
                  icon: const Icon(Icons.emoji_events_outlined),
                  label: 'Completed Courses',
                ),
                NavigationDestination(
                  selectedIcon: _buildActiveIcon(Icons.bar_chart, colorScheme),
                  icon: const Icon(Icons.bar_chart_outlined),
                  label: 'Statistics',
                ),
                NavigationDestination(
                  selectedIcon: _buildActiveIcon(Icons.account_circle, colorScheme),
                  icon: const Icon(Icons.account_circle_outlined),
                  label: 'Account',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}