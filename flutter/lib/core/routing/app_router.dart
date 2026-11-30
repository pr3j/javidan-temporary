import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/archive/archive_screen.dart';
import '../../features/calendar/calendar_day_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/calendar/event_detail_screen.dart';
import '../../features/contribute/contribute_screen.dart';
import '../../features/creator/creator_screen.dart';
import '../../features/donation/donation_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/memory/person_detail_screen.dart';
import '../../features/memory/person_list_screen.dart';
import '../../features/opensource/open_source_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/language_screen.dart';
import '../../features/settings/more_screen.dart';
import '../../features/settings/notifications_screen.dart';
import '../../features/settings/offline_manager_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/theme_screen.dart';
import '../../features/shahnameh/shahnameh_landing_screen.dart';
import '../../features/shahnameh/shahnameh_reader_screen.dart';
import '../../features/source/source_provenance_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/supporters/supporters_screen.dart';
import 'main_scaffold.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/today', builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/shahnameh',
              builder: (context, state) => const ShahnamehLandingScreen(),
              routes: [
                GoRoute(
                  path: 'reader/:sectionId',
                  builder: (context, state) => ShahnamehReaderScreen(sectionId: state.pathParameters['sectionId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/calendar',
              builder: (context, state) => const CalendarScreen(),
              routes: [
                GoRoute(
                  path: 'day/:isoDate',
                  builder: (context, state) => CalendarDayScreen(isoDate: state.pathParameters['isoDate']!),
                ),
                GoRoute(
                  path: 'event/:eventId',
                  builder: (context, state) => EventDetailScreen(eventId: state.pathParameters['eventId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/memory',
              builder: (context, state) => const PersonListScreen(),
              routes: [
                GoRoute(
                  path: 'person/:personId',
                  builder: (context, state) => PersonDetailScreen(personId: state.pathParameters['personId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/archive', builder: (context, state) => const ArchiveScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/more',
              builder: (context, state) => const MoreScreen(),
              routes: [
                GoRoute(path: 'search', builder: (context, state) => const SearchScreen()),
                GoRoute(path: 'creator', builder: (context, state) => const CreatorScreen()),
                GoRoute(path: 'donation', builder: (context, state) => const DonationScreen()),
                GoRoute(path: 'supporters', builder: (context, state) => const SupportersScreen()),
                GoRoute(path: 'opensource', builder: (context, state) => const OpenSourceScreen()),
                GoRoute(path: 'contribute', builder: (context, state) => const ContributeScreen()),
                GoRoute(
                  path: 'source/:sourceId',
                  builder: (context, state) => SourceProvenanceScreen(sourceId: state.pathParameters['sourceId']!),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => const SettingsScreen(),
                  routes: [
                    GoRoute(path: 'language', builder: (context, state) => const LanguageScreen()),
                    GoRoute(path: 'theme', builder: (context, state) => const ThemeScreen()),
                    GoRoute(path: 'offline', builder: (context, state) => const OfflineManagerScreen()),
                    GoRoute(path: 'notifications', builder: (context, state) => const NotificationsScreen()),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});
