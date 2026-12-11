import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/database_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../privacy/presentation/private_gate.dart';
import '../../data/notes_repository.dart';
import '../../domain/note.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) => NotesRepository(ref.watch(userDatabaseProvider)));

class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final notesRevisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

String noteCategoryLabel(AppLocalizations l10n, NoteCategory c) => switch (c) {
      NoteCategory.salah => l10n.noteCatSalah,
      NoteCategory.quran => l10n.noteCatQuran,
      NoteCategory.hadith => l10n.noteCatHadith,
      NoteCategory.history => l10n.noteCatHistory,
      NoteCategory.daily => l10n.noteCatDaily,
      NoteCategory.other => l10n.noteCatOther,
    };

/// Questions & Islamic learning notes.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _query = '';
  NoteFilter _filter = NoteFilter.all;
  NoteCategory? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(notesRevisionProvider);
    final notes = ref.read(notesRepositoryProvider).list(query: _query, filter: _filter, category: _category);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return PrivateGate(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.notesTitle)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(Routes.noteNew),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.newEntry),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Card(
              color: context.reading.surfaceAlt,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: context.reading.accent),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l10n.notesDisclaimer, style: theme.textTheme.bodySmall)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (q) => setState(() => _query = q),
              decoration: InputDecoration(
                hintText: l10n.searchNotes,
                prefixIcon: const Icon(Icons.search_rounded),
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in NoteFilter.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(switch (f) {
                          NoteFilter.all => l10n.filterAll,
                          NoteFilter.questions => l10n.filterQuestions,
                          NoteFilter.unanswered => l10n.filterUnanswered,
                          NoteFilter.notes => l10n.filterNotes,
                          NoteFilter.important => l10n.filterImportant,
                        }),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in NoteCategory.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        label: Text(noteCategoryLabel(l10n, c)),
                        selected: _category == c,
                        onSelected: (on) => setState(() => _category = on ? c : null),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (notes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  _query.isEmpty && _filter == NoteFilter.all && _category == null ? l10n.notesEmpty : l10n.noMatches,
                  textAlign: TextAlign.center,
                ),
              ),
            for (final n in notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                    leading: Icon(
                      n.kind == NoteKind.question
                          ? (n.answered ? Icons.mark_chat_read_outlined : Icons.help_outline_rounded)
                          : Icons.sticky_note_2_outlined,
                      color: context.reading.accent,
                    ),
                    title: Text(n.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      [
                        noteCategoryLabel(l10n, n.category),
                        if (n.kind == NoteKind.question) n.answered ? l10n.answered : l10n.unanswered,
                        if (n.updatedAt != null) DateFormat.yMMMd(locale).format(n.updatedAt!),
                      ].join(' · '),
                    ),
                    trailing: n.important ? Icon(Icons.star_rounded, color: context.reading.accent) : null,
                    onTap: () => context.push(Routes.noteEdit(n.id)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.id});

  final int? id;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late StudyNote _note;
  late final TextEditingController _title, _body, _refs, _answer;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.id == null ? null : ref.read(notesRepositoryProvider).get(widget.id!);
    _missing = widget.id != null && existing == null;
    _note = existing ?? const StudyNote(id: 0, kind: NoteKind.question, title: '', category: NoteCategory.daily);
    _title = TextEditingController(text: _note.title);
    _body = TextEditingController(text: _note.body);
    _refs = TextEditingController(text: _note.references ?? '');
    _answer = TextEditingController(text: _note.answer ?? '');
  }

  @override
  void dispose() {
    for (final c in [_title, _body, _refs, _answer]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    ref.read(notesRepositoryProvider).save(_note.copyWith(
          title: _title.text,
          body: _body.text,
          references: _refs.text,
          answer: _answer.text,
        ));
    ref.read(notesRevisionProvider.notifier).bump();
    context.pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteEntryTitle),
        content: Text(l10n.cannotUndo),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(notesRepositoryProvider).delete(_note.id);
    ref.read(notesRevisionProvider.notifier).bump();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missing) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
    final isQuestion = _note.kind == NoteKind.question;
    InputDecoration deco(String label, {String? hint}) => InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: true,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        );

    return PrivateGate(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.id == null ? l10n.newEntry : l10n.editEntry),
          actions: [
            if (widget.id != null)
              IconButton(tooltip: l10n.delete, onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded)),
            TextButton(onPressed: _title.text.trim().isEmpty ? null : _save, child: Text(l10n.save)),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<NoteKind>(
              segments: [
                ButtonSegment(value: NoteKind.question, icon: const Icon(Icons.help_outline_rounded), label: Text(l10n.kindQuestion)),
                ButtonSegment(value: NoteKind.note, icon: const Icon(Icons.sticky_note_2_outlined), label: Text(l10n.kindNote)),
              ],
              selected: {_note.kind},
              onSelectionChanged: (s) => setState(() => _note = _note.copyWith(kind: s.first)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: deco(isQuestion ? l10n.questionLabel : l10n.titleLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _body,
              minLines: 3,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: deco(isQuestion ? l10n.questionDetailsLabel : l10n.noteBodyLabel),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<NoteCategory>(
              isExpanded: true,
              initialValue: _note.category,
              decoration: deco(l10n.categoryLabel),
              items: [
                for (final c in NoteCategory.values) DropdownMenuItem(value: c, child: Text(noteCategoryLabel(l10n, c))),
              ],
              onChanged: (c) => setState(() => _note = _note.copyWith(category: c)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _refs,
              minLines: 2,
              maxLines: 6,
              decoration: deco(l10n.referencesLabel, hint: l10n.referencesHint),
            ),
            if (isQuestion) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.markAnswered),
                value: _note.answered,
                onChanged: (v) => setState(() => _note = _note.copyWith(answered: v)),
              ),
              if (_note.answered)
                TextField(
                  controller: _answer,
                  minLines: 3,
                  maxLines: 12,
                  decoration: deco(l10n.answerLabel, hint: l10n.answerHint),
                ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.markImportant),
              value: _note.important,
              onChanged: (v) => setState(() => _note = _note.copyWith(important: v)),
            ),
          ],
        ),
      ),
    );
  }
}
