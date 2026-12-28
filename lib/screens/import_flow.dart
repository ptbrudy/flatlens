import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/package_transfer_service.dart';
import '../state/app_controller.dart';
import '../widgets/common.dart';

/// Imports a shared flat straight away; a backup asks first whether to add to
/// or replace what is on the phone.
Future<void> importFlatLensFile(
  BuildContext context,
  AppController controller,
  FlatLensFile file,
) async {
  final l10n = AppLocalizations.of(context)!;
  if (!file.isBackup) {
    final saved = await controller.importFile(file);
    if (saved && context.mounted) showMessage(context, l10n.packageImported);
    return;
  }

  var replace = false;
  if (controller.visits.isNotEmpty) {
    final answer = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.backupRestore),
        content: Text(l10n.backupConfirm('${file.visitCount}')),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancel)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.backupReplace),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.addLabel),
          ),
        ],
      ),
    );
    if (answer == null) return;
    replace = answer;
  } else {
    // Nothing to lose, and a new phone should also get the settings back.
    replace = true;
  }
  final saved = await controller.importFile(file, replace: replace);
  if (saved && context.mounted) showMessage(context, l10n.backupRestored);
}

Future<void> pickAndImport(BuildContext context, AppController controller) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final file = await PackageTransferService.pick();
    if (file == null || !context.mounted) return;
    await importFlatLensFile(context, controller, file);
  } catch (_) {
    if (context.mounted) showMessage(context, l10n.importError);
  }
}
