import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app without ever leaving a blank screen: a splash while async
/// setup runs, and an error screen with Retry if it fails.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<LocalStorageService> _init = _initialize();

  Future<LocalStorageService> _initialize() async {
    await EasyLocalization.ensureInitialized(); // fatal if it fails
    try {
      return SharedPrefsKeyValueStore(await SharedPreferences.getInstance());
    } catch (e, s) {
      // Not fatal: read state just won't survive a restart.
      debugPrint('Storage unavailable, using memory: $e\n$s');
      return InMemoryKeyValueStore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LocalStorageService>(
      future: _init,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _BootShell(
            child: _BootError(
              onRetry: () => setState(() => _init = _initialize()),
            ),
          );
        }
        final store = snapshot.data;
        if (store == null) {
          return const _BootShell(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('bn')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          child: ProviderScope(
            overrides: [keyValueStoreProvider.overrideWithValue(store)],
            child: const App(),
          ),
        );
      },
    );
  }
}

class _BootShell extends StatelessWidget {
  const _BootShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    home: Scaffold(body: child),
  );
}

/// Plain English on purpose: localization itself may be what failed to start,
/// so these can't come from `LocaleKeys` (the generator only covers text that
/// is shown after `EasyLocalization` is up).
abstract final class _BootText {
  static const title = "Couldn't start the app";
  static const retry = 'Retry';
}

/// Shown when startup fails, before any translations exist.
class _BootError extends StatelessWidget {
  const _BootError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final sp = context.sp;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(sp.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 48,
              color: context.colors.error,
            ),
            SizedBox(height: sp.lg),
            Text(
              _BootText.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: sp.lg),
            FilledButton(
              onPressed: onRetry,
              child: const Text(_BootText.retry),
            ),
          ],
        ),
      ),
    );
  }
}
