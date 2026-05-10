import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_tracker/models/place_form_prefill.dart';
import 'package:travel_tracker/router/auth_refresh.dart';
import 'package:travel_tracker/views/discover_attraction_screen.dart';
import 'package:travel_tracker/views/discover_city_screen.dart';
import 'package:travel_tracker/views/discover_countries_screen.dart';
import 'package:travel_tracker/views/discover_country_screen.dart';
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
        path: '/discover',
        name: 'discover',
        builder: (context, state) => const DiscoverCountriesScreen(),
        routes: [
          GoRoute(
            path: ':countryId',
            builder: (context, state) {
              final id = state.pathParameters['countryId']!;
              return DiscoverCountryScreen(countryId: id);
            },
            routes: [
              GoRoute(
                path: 'city/:cityId',
                builder: (context, state) {
                  final cid = state.pathParameters['countryId']!;
                  final cityId = state.pathParameters['cityId']!;
                  return DiscoverCityScreen(countryId: cid, cityId: cityId);
                },
                routes: [
                  GoRoute(
                    path: 'place/:placeId',
                    builder: (context, state) {
                      final cid = state.pathParameters['countryId']!;
                      final cityId = state.pathParameters['cityId']!;
                      final pid = state.pathParameters['placeId']!;
                      return DiscoverAttractionScreen(
                        countryId: cid,
                        cityId: cityId,
                        placeId: pid,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/map',
        name: 'map',
        builder: (context, state) => const MapScreen(),
      ),
      GoRoute(
        path: '/place/new',
        name: 'placeNew',
        builder: (context, state) {
          final extra = state.extra;
          final prefill = extra is PlaceFormPrefill ? extra : null;
          return PlaceFormScreen(prefill: prefill);
        },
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
