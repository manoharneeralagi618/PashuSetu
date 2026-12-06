import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'screens/auth/login_screen.dart';
import 'screens/shell.dart';
import 'state/check_draft.dart';
import 'state/farm.dart';
import 'state/session.dart';
import 'widgets/pashusetu_emblem.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabasePublishableKey);
  final session = SessionState();
  await session.start();
  runApp(PashuSetuApp(session: session));
}

class PashuSetuApp extends StatelessWidget {
  final SessionState session;

  const PashuSetuApp({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider(create: (_) => FarmState()),
        ChangeNotifierProvider(create: (_) => CheckDraft()),
      ],
      child: Consumer<SessionState>(
        builder: (context, s, _) => MaterialApp(
          title: 'PashuSetu',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: s.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: switch (s.status) {
            SessionStatus.loading => const _Splash(),
            SessionStatus.signedOut => const LoginScreen(),
            SessionStatus.error => _ErrorScreen(onRetry: s.loadProfile, onSignOut: s.signOut),
            SessionStatus.signedIn => AppShell(key: AppShell.globalKey),
          },
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: PashuSetuEmblem(size: 96)));
  }
}

class _ErrorScreen extends StatelessWidget {
  final Future<void> Function() onRetry;
  final Future<void> Function() onSignOut;

  const _ErrorScreen({required this.onRetry, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PashuSetuEmblem(size: 72),
              const SizedBox(height: 24),
              Text(t.serverUnreachable, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: Text(t.retry)),
              TextButton(onPressed: onSignOut, child: Text(t.signOut)),
            ],
          ),
        ),
      ),
    );
  }
}
