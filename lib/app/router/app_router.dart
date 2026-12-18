import 'package:flutter/widgets.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import '../../features/admin/views/report_queue_view.dart';
import '../../features/auth/stores/session_store.dart';
import '../../features/auth/views/welcome_view.dart';
import '../../features/bible/views/book_view.dart';
import '../../features/bible/views/books_view.dart';
import '../../features/bible/views/chapter_view.dart';
import '../../features/circles/views/circle_detail_view.dart';
import '../../features/circles/views/circles_view.dart';
import '../../features/home/views/home_view.dart';
import '../../features/points/views/points_view.dart';
import '../../features/prayers/views/my_request_view.dart';
import '../../features/prayers/views/prayers_view.dart';
import '../shell/app_shell.dart';
import '../views/loading_view.dart';

/// `/loading` while a saved session is checked, `/welcome` until signed in; then the five tabs
/// inside the shell. A book opens at `/bible/genesis` and a chapter at `/bible/genesis/1`, over the
/// Bible tab so the bottom bar stays. `?version=de-tkw` opens a downloaded copy while offline.
GoRouter buildRouter(SessionStore session) {
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: session,
    redirect: (context, state) {
      final here = state.matchedLocation;
      final target = switch (session.status) {
        SessionStatus.restoring => '/loading',
        SessionStatus.signedOut => '/welcome',
        // Opened without a connection, start on the books downloaded on this device: they read
        // offline, while Home needs the server.
        SessionStatus.signedIn => (here == '/welcome' || here == '/loading') ? (session.isOffline ? '/bible' : '/home') : null,
      };
      return target == here ? null : target;
    },
    routes: [
      GoRoute(
        path: '/loading',
        pageBuilder: (context, state) => const NoTransitionPage(child: LoadingView()),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, state) => const NoTransitionPage(child: WelcomeView()),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(child: HomeView()),
          ),
          GoRoute(
            path: '/bible',
            pageBuilder: (context, state) => const NoTransitionPage(child: BooksView()),
            routes: [
              GoRoute(
                path: ':book',
                builder: (context, state) =>
                    BookView(bookId: state.pathParameters['book']!, version: state.uri.queryParameters['version']),
                routes: [
                  GoRoute(
                    path: ':chapter',
                    builder: (context, state) => ChapterView(
                      book: state.pathParameters['book']!,
                      chapter: int.tryParse(state.pathParameters['chapter']!) ?? 1,
                      version: state.uri.queryParameters['version'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/prayers',
            pageBuilder: (context, state) => const NoTransitionPage(child: PrayersView()),
            routes: [
              // One of your requests, over For me so swiping back returns there.
              GoRoute(
                path: 'request/:id',
                builder: (context, state) => MyRequestView(
                  key: ValueKey(state.pathParameters['id']),
                  requestId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/circles',
            pageBuilder: (context, state) => const NoTransitionPage(child: CirclesView()),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => CircleDetailView(
                  key: ValueKey(state.pathParameters['id']),
                  circleId: state.pathParameters['id']!,
                  openPrayers: state.uri.queryParameters['tab'] == 'prayers',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/points',
            pageBuilder: (context, state) => const NoTransitionPage(child: PointsView()),
          ),
          // Admin report queue, pushed over Home so swiping back returns there. No tab is selected.
          GoRoute(
            path: '/admin',
            builder: (context, state) => const ReportQueueView(),
          ),
        ],
      ),
    ],
  );
}
