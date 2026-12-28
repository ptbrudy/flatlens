import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/incoming_file_service.dart';
import '../services/package_transfer_service.dart';
import '../state/app_controller.dart';
import '../widgets/common.dart';
import 'compare_screen.dart';
import 'import_flow.dart';
import 'settings_screen.dart';
import 'visit_cockpit_screen.dart';
import 'visits_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  StreamSubscription<AppProblem>? _problems;
  final IncomingFileService _incoming = IncomingFileService();

  @override
  void initState() {
    super.initState();
    _problems = widget.controller.problems.listen((_) {
      if (mounted) showMessage(context, AppLocalizations.of(context)!.storageError);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _incoming.listen(_openIncoming, _incomingFailed);
    });
  }

  @override
  void dispose() {
    _problems?.cancel();
    _incoming.dispose();
    super.dispose();
  }

  void _incomingFailed() {
    if (mounted) showMessage(context, AppLocalizations.of(context)!.importError);
  }

  Future<void> _openIncoming(Uint8List bytes) async {
    if (!mounted) return;
    final FlatLensFile file;
    try {
      file = PackageTransferService.open(bytes);
    } catch (_) {
      _incomingFailed();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _tabIndex = 0);
    await importFlatLensFile(context, widget.controller, file);
  }

  Future<void> _createNewVisit() async {
    final l10n = AppLocalizations.of(context)!;
    final visit = await widget.controller.createBlankVisit(
      defaultTitle: '${l10n.newVisit} ${widget.controller.visits.length + 1}',
    );
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VisitCockpitScreen(visitId: visit.id, controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) => _buildShell(context),
    );
  }

  Widget _buildShell(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: <Widget>[
          VisitsScreen(controller: widget.controller, onCreateVisit: _createNewVisit),
          CompareScreen(controller: widget.controller),
          SettingsScreen(controller: widget.controller),
        ],
      ),
      floatingActionButton: _tabIndex == 0 && widget.controller.visits.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _createNewVisit,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.newVisit),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.apartment_rounded),
            label: l10n.tabVisits,
          ),
          NavigationDestination(
            icon: const Icon(Icons.balance_rounded),
            label: l10n.tabCompare,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_rounded),
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}
