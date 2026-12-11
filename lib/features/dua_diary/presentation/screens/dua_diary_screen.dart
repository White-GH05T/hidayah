import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/database_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../privacy/presentation/private_gate.dart';
import '../../data/dua_repository.dart';
import '../../domain/dua.dart';

final duaRepositoryProvider = Provider<DuaRepository>((ref) => DuaRepository(ref.watch(userDatabaseProvider)));

class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final duaRevisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

String duaCategoryLabel(AppLocalizations l10n, DuaCategory c) => switch (c) {
      DuaCategory.family => l10n.duaCatFamily,
      DuaCategory.health => l10n.duaCatHealth,
      DuaCategory.knowledge => l10n.duaCatKnowledge,
      DuaCategory.work => l10n.duaCatWork,
      DuaCategory.protection => l10n.duaCatProtection,
      DuaCategory.gratitude => l10n.duaCatGratitude,
      DuaCategory.personal => l10n.duaCatPersonal,
    };

IconData duaCategoryIcon(DuaCategory c) => switch (c) {
      DuaCategory.family => Icons.family_restroom_rounded,
      DuaCategory.health => Icons.healing_rounded,
      DuaCategory.knowledge => Icons.school_outlined,
      DuaCategory.work => Icons.work_outline_rounded,
      DuaCategory.protection => Icons.shield_outlined,
      DuaCategory.gratitude => Icons.favorite_border_rounded,
      DuaCategory.personal => Icons.person_outline_rounded,
    };

class DuaDiaryScreen extends ConsumerStatefulWidget {
  const DuaDiaryScreen({super.key});

  @override
  ConsumerState<DuaDiaryScreen> createState() => _DuaDiaryScreenState();
}

class _DuaDiaryScreenState extends ConsumerState<DuaDiaryScreen> {
  String _query = '';
  DuaFilter _filter = DuaFilter.all;
  DuaCategory? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(duaRevisionProvider);
    final repo = ref.read(duaRepositoryProvider);
    final duas = repo.list(query: _query, filter: _filter, category: _category);
    final counts = repo.counts();
    final locale = Localizations.localeOf(context).toLanguageTag();

    return PrivateGate(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.moduleDuaDiary)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(Routes.duaNew),
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(l10n.newDua),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Text(l10n.duaDiaryIntro, style: theme.textTheme.bodySmall),
            if (counts.total > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.duaCounts(counts.total, counts.answered),
                    style: theme.textTheme.labelMedium?.copyWith(color: context.reading.accent)),
              ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (q) => setState(() => _query = q),
              decoration: InputDecoration(
                hintText: l10n.searchDuas,
                prefixIcon: const Icon(Icons.search_rounded),
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in DuaFilter.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(switch (f) {
                          DuaFilter.all => l10n.filterAll,
                          DuaFilter.active => l10n.filterActive,
                          DuaFilter.answered => l10n.filterAnswered,
                          DuaFilter.important => l10n.filterImportant,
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
                  for (final c in DuaCategory.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        avatar: Icon(duaCategoryIcon(c), size: 16),
                        label: Text(duaCategoryLabel(l10n, c)),
                        selected: _category == c,
                        onSelected: (on) => setState(() => _category = on ? c : null),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (duas.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  _query.isEmpty && _filter == DuaFilter.all && _category == null ? l10n.duaEmpty : l10n.noMatches,
                  textAlign: TextAlign.center,
                ),
              ),
            for (final d in duas)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(Routes.duaEdit(d.id)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(duaCategoryIcon(d.category), size: 18, color: context.reading.accent),
                              const SizedBox(width: 6),
                              Text(duaCategoryLabel(l10n, d.category),
                                  style: theme.textTheme.labelMedium?.copyWith(color: context.reading.accent)),
                              const Spacer(),
                              if (d.important) Icon(Icons.star_rounded, size: 18, color: context.reading.accent),
                              if (d.answered) ...[
                                const SizedBox(width: 6),
                                Chip(
                                  label: Text(l10n.answered),
                                  avatar: const Icon(Icons.check_circle_rounded, size: 16),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(d.title, style: theme.textTheme.titleMedium),
                          if (d.body.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(d.body, maxLines: 3, overflow: TextOverflow.ellipsis),
                            ),
                          const SizedBox(height: 6),
                          Text(DateFormat.yMMMd(locale).format(d.date), style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Create (id == null) or edit a dua.
class DuaEditorScreen extends ConsumerStatefulWidget {
  const DuaEditorScreen({super.key, this.id});

  final int? id;

  @override
  ConsumerState<DuaEditorScreen> createState() => _DuaEditorScreenState();
}

class _DuaEditorScreenState extends ConsumerState<DuaEditorScreen> {
  late Dua _dua;
  late final TextEditingController _title, _body, _notes;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.id == null ? null : ref.read(duaRepositoryProvider).get(widget.id!);
    _missing = widget.id != null && existing == null;
    _dua = existing ?? Dua(id: 0, title: '', category: DuaCategory.personal, date: DateTime.now());
    _title = TextEditingController(text: _dua.title);
    _body = TextEditingController(text: _dua.body);
    _notes = TextEditingController(text: _dua.privateNotes ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(duaRepositoryProvider).save(_dua.copyWith(title: _title.text, body: _body.text, privateNotes: _notes.text));
    ref.read(duaRevisionProvider.notifier).bump();
    context.pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteDuaTitle),
        content: Text(l10n.cannotUndo),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(duaRepositoryProvider).delete(_dua.id);
    ref.read(duaRevisionProvider.notifier).bump();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (_missing) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
    InputDecoration deco(String label, {String? hint}) => InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: true,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        );

    return PrivateGate(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.id == null ? l10n.newDua : l10n.editDua),
          actions: [
            if (widget.id != null)
              IconButton(tooltip: l10n.delete, onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded)),
            TextButton(onPressed: _title.text.trim().isEmpty ? null : _save, child: Text(l10n.save)),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: deco(l10n.duaTitleLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _body,
              minLines: 4,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: deco(l10n.duaTextLabel, hint: l10n.duaTextHint),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DuaCategory>(
              isExpanded: true,
              initialValue: _dua.category,
              decoration: deco(l10n.categoryLabel),
              items: [
                for (final c in DuaCategory.values)
                  DropdownMenuItem(value: c, child: Text(duaCategoryLabel(l10n, c))),
              ],
              onChanged: (c) => setState(() => _dua = _dua.copyWith(category: c)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(l10n.dateLabel),
              trailing: Text(DateFormat.yMMMd(locale).format(_dua.date)),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _dua.date,
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (d != null) setState(() => _dua = _dua.copyWith(date: d));
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.star_outline_rounded),
              title: Text(l10n.markImportant),
              value: _dua.important,
              onChanged: (v) => setState(() => _dua = _dua.copyWith(important: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.check_circle_outline_rounded),
              title: Text(l10n.markAnswered),
              subtitle: _dua.answered && _dua.answeredAt != null
                  ? Text(DateFormat.yMMMd(locale).format(_dua.answeredAt!))
                  : null,
              value: _dua.answered,
              onChanged: (v) => setState(
                () => _dua = _dua.copyWith(answered: v, answeredAt: v ? DateTime.now() : null, clearAnsweredAt: !v),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 8,
              decoration: deco(l10n.privateNotesLabel),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: context.reading.accent),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.storedOnDevice, style: Theme.of(context).textTheme.bodySmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
