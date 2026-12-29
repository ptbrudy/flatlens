import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../core/l10n_helpers.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Pieces shared by the visit screen and the guided visit.

class ChecklistSection extends StatelessWidget {
  const ChecklistSection({super.key, required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = controller.settings.visibleChecklist;
    return Card(
      child: Column(
        children: <Widget>[
          for (final (index, item) in items.indexed) ...<Widget>[
            if (index > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.checklistItemLabel(item),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                  ),
                  RatingPicker(
                    rating: visit.ratingFor(item.key),
                    label: l10n.checklistItemLabel(item),
                    onChanged: (rating) => controller.upsertVisit(
                      visit.copyWith(
                        checklist: <String, CheckRating>{...visit.checklist, item.key: rating},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Good, fair or poor. Each has its own shape, so it reads without colour.
/// Tapping the selected one clears it.
class RatingPicker extends StatelessWidget {
  const RatingPicker({
    super.key,
    required this.rating,
    required this.label,
    required this.onChanged,
  });

  final CheckRating rating;
  final String label;
  final ValueChanged<CheckRating> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = <(CheckRating, IconData, Color)>[
      (CheckRating.good, Icons.check_rounded, FlatLensColors.goodOf(context)),
      (CheckRating.fair, Icons.remove_rounded, FlatLensColors.sunTextOf(context)),
      (CheckRating.poor, Icons.close_rounded, FlatLensColors.badOf(context)),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final (value, icon, color) in options)
          Semantics(
            button: true,
            selected: rating == value,
            label: '$label: ${l10n.ratingLabel(value)}',
            excludeSemantics: true,
            child: Tooltip(
              message: l10n.ratingLabel(value),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => onChanged(rating == value ? CheckRating.unknown : value),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 40,
                      height: 34,
                      decoration: BoxDecoration(
                        color: rating == value ? color : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: rating == value ? color : FlatLensColors.lineOf(context),
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: rating == value ? FlatLensColors.sheetOf(context) : color,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class QuestionsSection extends StatelessWidget {
  const QuestionsSection({super.key, required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  FlatVisit get _latest => controller.findById(visit.id) ?? visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Column(
            children: <Widget>[
              for (final (index, question) in visit.allQuestions.indexed) ...<Widget>[
                if (index > 0) const Divider(),
                _QuestionRow(
                  key: ValueKey<String>(question.key),
                  question: question,
                  label: l10n.questionLabel(question),
                  onAnswer: (text) => controller.upsertVisit(
                    _latest.withQuestion(question.copyWith(answer: text)),
                  ),
                  onRemove: question.isCustom
                      ? () => controller.upsertVisit(
                            _latest.copyWith(
                              questions:
                                  _latest.questions.where((q) => q.key != question.key).toList(),
                            ),
                          )
                      : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        AddItemField(
          hint: l10n.questionAdd,
          onAdd: (text) => controller.upsertVisit(
            _latest.withQuestion(
              VisitQuestion(key: 'custom_${const Uuid().v4()}', text: text),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuestionRow extends StatefulWidget {
  const _QuestionRow({
    super.key,
    required this.question,
    required this.label,
    required this.onAnswer,
    required this.onRemove,
  });

  final VisitQuestion question;
  final String label;
  final ValueChanged<String> onAnswer;
  final VoidCallback? onRemove;

  @override
  State<_QuestionRow> createState() => _QuestionRowState();
}

class _QuestionRowState extends State<_QuestionRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final answered = widget.question.isAnswered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  answered ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: 21,
                  color: answered
                      ? FlatLensColors.goodOf(context)
                      : FlatLensColors.mutedOf(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(widget.label, style: const TextStyle(fontSize: 15, height: 1.3)),
                      if (answered && !_open)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            widget.question.answer,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  color: FlatLensColors.mutedOf(context),
                ),
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SavedTextField(
                    value: widget.question.answer,
                    hint: l10n.questionAnswerHint,
                    maxLines: 4,
                    onChanged: widget.onAnswer,
                  ),
                ),
                if (widget.onRemove != null)
                  IconButton(
                    tooltip: l10n.questionRemove,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: widget.onRemove,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class ProsConsSection extends StatelessWidget {
  const ProsConsSection({super.key, required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  FlatVisit get _latest => controller.findById(visit.id) ?? visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        Section(
          title: l10n.prosTitle,
          child: _TextList(
            items: visit.pros,
            icon: Icons.add_rounded,
            color: FlatLensColors.goodOf(context),
            onChanged: (items) => controller.upsertVisit(_latest.copyWith(pros: items)),
          ),
        ),
        Section(
          title: l10n.consTitle,
          child: _TextList(
            items: visit.cons,
            icon: Icons.remove_rounded,
            color: FlatLensColors.badOf(context),
            onChanged: (items) => controller.upsertVisit(_latest.copyWith(cons: items)),
          ),
        ),
      ],
    );
  }
}

class _TextList extends StatelessWidget {
  const _TextList({
    required this.items,
    required this.icon,
    required this.color,
    required this.onChanged,
  });

  final List<String> items;
  final IconData icon;
  final Color color;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        for (final (index, item) in items.indexed)
          Row(
            children: <Widget>[
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(child: Text(item, style: const TextStyle(fontSize: 15.5, height: 1.3))),
              IconButton(
                tooltip: l10n.removeLabel,
                icon: Icon(Icons.close_rounded, size: 19, color: FlatLensColors.mutedOf(context)),
                onPressed: () => onChanged(<String>[...items]..removeAt(index)),
              ),
            ],
          ),
        AddItemField(
          hint: l10n.addItemHint,
          onAdd: (text) => onChanged(<String>[...items, text]),
        ),
      ],
    );
  }
}

class AddItemField extends StatefulWidget {
  const AddItemField({super.key, required this.hint, required this.onAdd});

  final String hint;
  final ValueChanged<String> onAdd;

  @override
  State<AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<AddItemField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    widget.onAdd(text);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: widget.hint,
        suffixIcon: IconButton(
          tooltip: AppLocalizations.of(context)!.addLabel,
          icon: const Icon(Icons.add_circle_outline_rounded),
          onPressed: _submit,
        ),
      ),
    );
  }
}

/// How the street feels, the trip to work and the lift.
class LocationSection extends StatelessWidget {
  const LocationSection({super.key, required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  FlatVisit get _latest => controller.findById(visit.id) ?? visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.locationRatingLabel, style: const TextStyle(fontSize: 15)),
            Row(
              children: <Widget>[
                for (int star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: '$star/5',
                    icon: Icon(
                      star <= visit.locationRating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: FlatLensColors.primaryOf(context),
                      size: 28,
                    ),
                    onPressed: () => controller.upsertVisit(
                      visit.copyWith(locationRating: star == visit.locationRating ? 0 : star),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SavedTextField(
              label: l10n.commuteLabel,
              value: visit.commuteMinutes > 0 ? '${visit.commuteMinutes}' : '',
              keyboardType: TextInputType.number,
              onChanged: (text) => controller.upsertVisit(
                _latest.copyWith(commuteMinutes: int.tryParse(text.trim()) ?? 0),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.elevatorLabel, style: const TextStyle(fontSize: 15)),
              value: visit.hasElevator,
              onChanged: (on) => controller.upsertVisit(visit.copyWith(hasElevator: on)),
            ),
          ],
        ),
      ),
    );
  }
}
