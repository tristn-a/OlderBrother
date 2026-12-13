import 'package:flutter/material.dart';
import 'theme_controller.dart';

class SettingsBottomSheet extends StatelessWidget {
  final bool isLoggedIn;

  const SettingsBottomSheet({
    super.key,
    required this.isLoggedIn,
  });

  static void show(BuildContext context, {required bool isLoggedIn}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Settings',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(24),
            ),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.78,
              height: double.infinity,
              child: SettingsBottomSheet(isLoggedIn: isLoggedIn),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, seconaryAnimation, child) {
        //animates from off screen right to resting position
        final slideAnimation = Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));
        
        return SlideTransition(
          position: slideAnimation,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            //scrollable list settings
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                // Logged in settings, hidden when logged in
                  if (isLoggedIn) ...[
                    _buildSectionHeader('Account'),
                    ListTile(
                      leading: const Icon(Icons.person_outlined),
                      title: const Text('Edit Profile'),
                      onTap: () {
                        Navigator.pop(context);
                        // add navigation to edit profile/ user settings
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Security & Password'),
                      onTap: () {
                        Navigator.pop(context);
                        // Add navigation to security
                      },
                    ),
                    const Divider(),
                  ],

                //App settings, always visibile, regardless of account signed in or not

                _buildSectionHeader('App Settings'),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: ThemeController.themeMode,
                  builder: (context, mode, _) {
                    return ListTile(
                      leading: Icon(
                        mode == ThemeMode.dark
                          ? Icons.dark_mode_outlined
                          : mode == ThemeMode.light
                            ? Icons.light_mode_outlined
                            : Icons.brightness_auto_outlined,
                      ),
                      title: const Text('Appearance'),
                      trailing: Text(
                        ThemeController.currentLabel,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      onTap: () {
                        ThemeController.cycleTheme();
                      },
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: const Text('Notifcations'),
                  onTap: () {
                    Navigator.pop(context);
                    //Add notification preference settings here
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About Older Brother'),
                  onTap: () {
                    Navigator.pop(context);
                    // Add app version / any license data in here
                  },
                ),

                //Log out button, only displayed if logged in

                if (isLoggedIn) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Log out', style: TextStyle(color: Colors.red)),
                    onTap: () {
                      Navigator.pop(context);
                      // Add sign out logic here
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}