import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/bookmark.dart';
import '../controllers/bookmarks_providers.dart';

/// Localised names for the starter collections.
List<String> defaultCollectionNames(AppLocalizations l10n) => [
      l10n.collectionDailyReading,
      l10n.collectionMemorization,
      l10n.collectionImportantVerses,
      l10n.collectionFamilyReading,
      l10n.collectionStudyNotes,
    ];

/// Adds a bookmark for [surah]:[ayah] (optionally a range), or edits
/// [existing]. Returns true if something was saved or deleted.
Future<bool?> showBookmarkEditor(
  BuildContext context, {
  required int surah,
  required int ayah,
  required int verseCount,
  required String surahName,
  Bookmark? existing,
}) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: _BookmarkEditor(
          surah: surah,
          ayah: existing?.ayahStart ?? ayah,
          verseCount: verseCount,
          surahName: surahName,
          existing: existing,
        ),
      ),
    );

class _BookmarkEditor extends ConsumerStatefulWidget {
  const _BookmarkEditor({
    required this.surah,
    required this.ayah,
    required this.verseCount,
    required this.surahName,
    this.existing,
  });

  final int surah;
  final int ayah;
  final int verseCount;
  final String surahName;
  final Bookmark? existing;

  @override
  ConsumerState<_BookmarkEditor> createState() => _BookmarkEditorState();
}

class _BookmarkEditorState extends ConsumerState<_BookmarkEditor> {
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  late int _end = widget.existing?.ayahEnd ?? widget.ayah;
  late int? _color = widget.existing?.color;
  int? _collectionId;

  @override
  void initState() {
    super.initState();
    _collectionId = widget.existing?.collectionId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookmarkActionsProvider).ensureDefaults(defaultCollectionNames(AppLocalizations.of(context)));
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _newCollection() async {
    final l10n = AppLocalizations.of(context);
    final name = await showCollectionNameDialog(context, title: l10n.newCollection);
    if (name == null) return;
    final count = ref.read(collectionsProvider).length;
    final id = ref.read(bookmarkActionsProvider).createCollection(name, bookmarkPalette[count % bookmarkPalette.length]);
    setState(() => _collectionId = id);
  }

  void _save() {
    final actions = ref.read(bookmarkActionsProvider);
    final existing = widget.existing;
    if (existing == null) {
      actions.addBookmark(
        collectionId: _collectionId!,
        surah: widget.surah,
        ayahStart: widget.ayah,
        ayahEnd: _end,
        note: _note.text,
        color: _color,
      );
    } else {
      actions.updateBookmark(
        existing.id,
        note: _note.text,
        clearNote: _note.text.trim().isEmpty,
        color: _color,
        collectionId: _collectionId,
      );
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final collections = ref.watch(collectionsProvider);
    _collectionId ??= collections.isEmpty ? null : collections.first.id;
    final isEdit = widget.existing != null;
    final reference = _end > widget.ayah
        ? '${widget.surah}:${widget.ayah}–$_end'
        : '${widget.surah}:${widget.ayah}';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isEdit ? l10n.editBookmark : l10n.addBookmark, style: theme.textTheme.titleLarge),
          Text('${widget.surahName} · $reference', style: theme.textTheme.bodyMedium),
          if (!isEdit) ...[
            const SizedBox(height: 16),
            Text(l10n.bookmarkRange.toUpperCase(), style: theme.textTheme.labelSmall),
            Row(
              children: [
                Text(l10n.throughVerse, style: theme.textTheme.bodyMedium),
                const Spacer(),
                IconButton.outlined(
                  tooltip: l10n.fewerVerses,
                  onPressed: _end > widget.ayah ? () => setState(() => _end--) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 56,
                  child: Text('$_end', textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                ),
                IconButton.outlined(
                  tooltip: l10n.moreVerses,
                  onPressed: _end < widget.verseCount ? () => setState(() => _end++) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(l10n.collectionLabel.toUpperCase(), style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in collections)
                ChoiceChip(
                  label: Text(c.name),
                  avatar: CircleAvatar(backgroundColor: Color(c.color), radius: 6),
                  selected: _collectionId == c.id,
                  onSelected: (_) => setState(() => _collectionId = c.id),
                ),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.newCollection),
                onPressed: _newCollection,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.colorLabel.toUpperCase(), style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          ColorPaletteRow(
            selected: _color,
            allowNone: true,
            noneLabel: l10n.useCollectionColor,
            onSelected: (c) => setState(() => _color = c),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.personalNote,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (isEdit)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                  onPressed: () {
                    ref.read(bookmarkActionsProvider).deleteBookmark(widget.existing!.id);
                    Navigator.pop(context, true);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.delete),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _collectionId == null ? null : _save,
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Row of colour swatches; [allowNone] adds a "default" swatch.
class ColorPaletteRow extends StatelessWidget {
  const ColorPaletteRow({
    super.key,
    required this.selected,
    required this.onSelected,
    this.allowNone = false,
    this.noneLabel,
  });

  final int? selected;
  final ValueChanged<int?> onSelected;
  final bool allowNone;
  final String? noneLabel;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    Widget swatch(int? color) {
      final isSelected = selected == color;
      return Semantics(
        selected: isSelected,
        button: true,
        label: color == null ? noneLabel : '#${color.toRadixString(16)}',
        child: InkResponse(
          onTap: () => onSelected(color),
          radius: 24,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color == null ? null : Color(color),
              border: Border.all(
                color: isSelected ? context.reading.accent : outline,
                width: isSelected ? 3 : 1,
              ),
            ),
            child: color == null ? Icon(Icons.format_color_reset_outlined, size: 18, color: outline) : null,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (allowNone) swatch(null),
        for (final c in bookmarkPalette) swatch(c),
      ],
    );
  }
}

Future<String?> showCollectionNameDialog(BuildContext context, {required String title, String? initial}) {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: l10n.collectionName),
        onSubmitted: (v) => Navigator.pop(context, v.trim().isEmpty ? null : v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () {
            final v = controller.text.trim();
            Navigator.pop(context, v.isEmpty ? null : v);
          },
          child: Text(l10n.save),
        ),
      ],
    ),
  ).whenComplete(controller.dispose);
}
