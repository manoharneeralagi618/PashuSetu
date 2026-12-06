import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../state/check_draft.dart';
import '../state/farm.dart';
import '../state/session.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/common.dart';
import '../widgets/pashusetu_emblem.dart';
import 'alerts_tab.dart';
import 'animal_form_screen.dart';
import 'animals_tab.dart';
import 'cases_tab.dart';
import 'check/select_animal_screen.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static final globalKey = GlobalKey<AppShellState>();

  /// Works from any screen, including routes pushed above the shell.
  static AppShellState of(BuildContext context) => globalKey.currentState!;

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) _load();
  }

  Future<void> _load() async {
    final farm = context.read<FarmState>();
    if (!context.read<SessionState>().isFarmer) return;
    farm.startConnectivityWatch();
    await farm.refresh();
    if (farm.pending.isNotEmpty && !farm.offline) {
      final n = await farm.syncPending();
      if (n > 0 && mounted) showMessage(context, context.t.uploadedPending(n));
    }
  }

  void goTo(int index) => setState(() => _index = index);

  /// Starts the "check my animal" flow, optionally for a known animal.
  Future<void> startCheck([String? animalId]) async {
    final farm = context.read<FarmState>();
    final draft = context.read<CheckDraft>();
    if (farm.animals.isEmpty) {
      final created = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AnimalFormScreen()));
      if (created == null || !mounted) return;
    }
    draft.start(animalId == null ? null : farm.animalById(animalId));
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SelectAnimalScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    if (!session.isFarmer) return const _ProfessionalNotice();
    final farm = context.watch<FarmState>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: const [HomeTab(), AnimalsTab(), CasesTab(), AlertsTab(), ProfileTab()],
        ),
      ),
      bottomNavigationBar: PashuBottomNavBar(
        currentIndex: _index,
        onTap: goTo,
        showAlertDot: farm.alerts.isNotEmpty,
      ),
    );
  }
}

class _ProfessionalNotice extends StatelessWidget {
  const _ProfessionalNotice();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const PashuSetuEmblem(size: 80),
              const SizedBox(height: 24),
              Text(context.t.professionalUseWeb, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => context.read<SessionState>().signOut(),
                child: Text(context.t.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
