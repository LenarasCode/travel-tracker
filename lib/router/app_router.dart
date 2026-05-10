import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_tracker/router/auth_refresh.dart';
import 'package:travel_tracker/views/home_screen.dart';
import 'package:travel_tracker/views/map_screen.dart';
import 'package:travel_tracker/views/place_detail_screen.dart';
import 'package:travel_tracker/views/place_form_screen.dart';

GoRouter createAppRouter(AuthRefreshNotifier refresh) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/map',
        name: 'map',
        builder: (context, state) => const MapScreen(),
      ),
      GoRoute(
        path: '/place/new',
        name: 'placeNew',
        builder: (context, state) => const PlaceFormScreen(),
      ),
      GoRoute(
        path: '/place/:id',
        name: 'placeDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PlaceDetailScreen(placeId: id);
        },
      ),
      GoRoute(
        path: '/place/:id/edit',
        name: 'placeEdit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PlaceFormScreen(placeId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Страница не найдена')),
      body: Center(child: Text(state.error?.message ?? 'Ошибка навигации')),
    ),
  );
}
