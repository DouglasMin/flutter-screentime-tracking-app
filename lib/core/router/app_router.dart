import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/goals/goals_page.dart';
import '../../features/history/app_detail_page.dart';
import '../../features/history/history_page.dart';
import '../../features/home/home_page.dart';
import '../../features/onboarding/intro_page.dart';
import '../../features/onboarding/permission_declined_page.dart';
import '../../features/onboarding/permission_explainer_page.dart';
import '../../features/onboarding/permission_granted_page.dart';
import '../../features/onboarding/widget_tutorial_page.dart';
import '../../features/settings/brainrot_scale_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/splash/splash_page.dart';

class AppRouter {
  const AppRouter._();

  static GoRouter build() {
    return GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashPage(),
        ),
        GoRoute(
          path: '/onboarding/intro',
          builder: (_, __) => const IntroPage(),
        ),
        GoRoute(
          path: '/onboarding/permission',
          builder: (_, __) => const PermissionExplainerPage(),
        ),
        GoRoute(
          path: '/onboarding/granted',
          builder: (_, __) => const PermissionGrantedPage(),
        ),
        GoRoute(
          path: '/onboarding/declined',
          builder: (_, __) => const PermissionDeclinedPage(),
        ),
        GoRoute(
          path: '/onboarding/widget-tutorial',
          builder: (_, __) => const WidgetTutorialPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (ctx, state, navShell) => _Shell(navShell: navShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (_, __) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/history',
                  builder: (_, __) => const HistoryPage(),
                  routes: [
                    GoRoute(
                      path: 'app/:bundleId',
                      builder: (_, state) => AppDetailPage(
                        bundleId: state.pathParameters['bundleId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/goals',
                  builder: (_, __) => const GoalsPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (_, __) => const SettingsPage(),
                  routes: [
                    GoRoute(
                      path: 'brainrot-scale',
                      builder: (_, __) => const BrainrotScalePage(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.navShell});
  final StatefulNavigationShell navShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navShell.currentIndex,
        onDestinationSelected: navShell.goBranch,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
