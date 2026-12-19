import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/appConfig.dart';
import 'core/providers/auth_state_provider.dart';
import 'core/router/route_provider.dart';
import 'core/storage/prefs_storage.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/profile/providers/meetly_user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); //ensures that Flutter’s engine and framework are properly initialized

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
      ],
      child: const AcadionApp(),
    ),
  );
}

class AcadionApp extends ConsumerWidget {
  const AcadionApp({super.key});



  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeNotifierProvider);
    final router = ref.watch(routerProvider);

    ref.listen<AuthStateNotifier>(authStateProvider, (_, next) {
      if (!next.isLoading &&
          next.isAuthenticated &&
          !Appconfig.useDummyData &&
          ref.read(meetlyUserProvider).id.isEmpty &&
          !ref.read(profileLoadingProvider)) {
        ref.read(meetlyUserProvider.notifier).loadProfile().catchError(
              (_) => ref.read(meetlyUserProvider),
            );
      }
    });

    return MaterialApp.router(
      title: 'Acadion School Management',
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,

    );
  }
}