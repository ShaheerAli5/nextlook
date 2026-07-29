import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/generation_record.dart';
import '../screens/app_shell.dart';
import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/loading_screen.dart';
import '../screens/result_screen.dart';
import '../screens/style_screen.dart';
import '../screens/upload_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final historyNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'history');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: homeNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: historyNavigatorKey,
            routes: [
              GoRoute(
                path: '/history',
                name: 'history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/upload',
        name: 'upload',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const UploadScreen(),
      ),
      GoRoute(
        path: '/style',
        name: 'style',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const StyleScreen(),
      ),
      GoRoute(
        path: '/loading',
        name: 'loading',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: '/result',
        name: 'result',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          final record = extra is GenerationRecord ? extra : null;
          return ResultScreen(record: record);
        },
      ),
    ],
  );
});
