import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/l10n/store_strings.dart';
import 'core/theme/store_theme.dart';
import 'features/store/presentation/store_home_screen.dart';
import 'features/store/presentation/store_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [storePrefsProvider.overrideWithValue(prefs)],
      child: const LounesStoreApp(),
    ),
  );
}

class LounesStoreApp extends ConsumerStatefulWidget {
  const LounesStoreApp({super.key});

  @override
  ConsumerState<LounesStoreApp> createState() => _LounesStoreAppState();
}

class _LounesStoreAppState extends ConsumerState<LounesStoreApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check real installed Android versions right after returning from installer!
    if (state == AppLifecycleState.resumed) {
      ref.read(storeAppsProvider.notifier).refreshInstalledVersionsOnly();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(storeSettingsProvider);
    final theme = StoreTheme.build(
      dark: settings.darkMode,
      langCode: settings.language.code,
    );

    return MaterialApp(
      title: 'Lns .dev Store',
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: settings.language.locale,
      supportedLocales: StoreLang.values.map((l) => l.locale).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: settings.language.direction,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const StoreHomeScreen(),
    );
  }
}
