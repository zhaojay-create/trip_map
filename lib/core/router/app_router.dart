import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/main_shell.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/packing_list_page.dart';
import '../../features/home/presentation/pages/expense_page.dart';
import '../../features/explore/presentation/pages/explore_page.dart';
import '../../features/explore/presentation/pages/guide_detail_page.dart';
import '../../features/explore/presentation/pages/footprint_page.dart';
import '../../features/companion/presentation/pages/companion_page.dart';
import '../../features/companion/presentation/pages/recruitment_detail_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/wallet_page.dart';
import '../../features/profile/presentation/pages/settings_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomePage()),
        ),
        GoRoute(
          path: '/explore',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ExplorePage()),
        ),
        GoRoute(
          path: '/companion',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CompanionPage()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProfilePage()),
        ),
      ],
    ),
    GoRoute(
      path: '/guide/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          GuideDetailPage(guideId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/packing-list',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PackingListPage(),
    ),
    GoRoute(
      path: '/expenses',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ExpensePage(),
    ),
    GoRoute(
      path: '/footprints',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const FootprintPage(),
    ),
    GoRoute(
      path: '/recruitment/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          RecruitmentDetailPage(teamId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallet',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const WalletPage(),
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);
