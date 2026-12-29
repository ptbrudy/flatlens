import 'package:material_ui/material_ui.dart';

import '../core/l10n_helpers.dart';
import '../l10n/app_localizations.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/visit_sections.dart';

class ChecklistEditorScreen extends StatelessWidget {
  const ChecklistEditorScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.checklistEdit)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              l10n.checklistEditHint,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: FlatLensColors.mutedOf(context),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: <Widget>[
                  for (final (index, item) in controller.settings.allChecklist.indexed) ...<Widget>[
                    if (index > 0) const Divider(),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: SwitchListTile(
                            title: Text(
                              l10n.checklistItemLabel(item),
                              style: const TextStyle(fontSize: 15.5),
                            ),
                            value: item.visible,
                            onChanged: (on) => controller.setChecklistItemVisible(item, on),
                          ),
                        ),
                        if (item.isCustom)
                          IconButton(
                            tooltip: l10n.removeLabel,
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => controller.removeChecklistItem(item),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            AddItemField(hint: l10n.checklistAddHint, onAdd: controller.addChecklistItem),
          ],
        ),
      ),
    );
  }
}
