import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_tracker/providers/place_list_provider.dart';
import 'package:travel_tracker/repositories/place_repository.dart';
import 'package:travel_tracker/services/cis_catalog_repository.dart';
import 'package:travel_tracker/router/app_router.dart';
import 'package:travel_tracker/router/auth_refresh.dart';
import 'package:travel_tracker/services/auth_service.dart';
import 'package:travel_tracker/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('ru');

  await dotenv.load(fileName: '.env');

  final url = dotenv.env['SUPABASE_URL'];
  final key = dotenv.env['SUPABASE_ANON_KEY'];
  if (url == null || key == null || url.isEmpty || key.isEmpty) {
    runApp(const TravelBootstrapError(message: 'Добавьте SUPABASE_URL и SUPABASE_ANON_KEY в файл .env'));
    return;
  }

  await Supabase.initialize(url: url, anonKey: key);

  final auth = AuthService(Supabase.instance.client);
  try {
    await auth.ensureSignedIn();
  } catch (e) {
    runApp(TravelBootstrapError(message: 'Не удалось войти в Supabase.\n$e'));
    return;
  }

  final refresh = AuthRefreshNotifier();
  final router = createAppRouter(refresh);

  runApp(
    MultiProvider(
      providers: [
        Provider<CisCatalogRepository>(
          create: (_) => CisCatalogRepository(),
        ),
        Provider<PlaceRepository>(
          create: (_) => PlaceRepository(Supabase.instance.client),
        ),
        ChangeNotifierProvider<PlaceListProvider>(
          create: (c) => PlaceListProvider(c.read<PlaceRepository>()),
        ),
      ],
      child: TravelRootApp(routerConfig: router),
    ),
  );
}

class TravelRootApp extends StatelessWidget {
  const TravelRootApp({super.key, required this.routerConfig});

  final RouterConfig<Object> routerConfig;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Travel Tracker',
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: routerConfig,
      debugShowCheckedModeBanner: false,
    );
  }
}

class TravelBootstrapError extends StatelessWidget {
  const TravelBootstrapError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Travel Tracker', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(message),
                const SizedBox(height: 16),
                const Text(
                  'Проверьте .env, включите Anonymous Auth в Supabase и выполните supabase/schema.sql.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
