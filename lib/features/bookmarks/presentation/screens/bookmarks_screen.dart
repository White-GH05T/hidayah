import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../quran/presentation/controllers/quran_providers.dart';
import '../../domain/entities/bookmark.dart';
import '../controllers/bookmarks_providers.dart';
import '../widgets/bookmark_editor_sheet.dart';

/// Bookmark collections and reading history.
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookmarkActionsProvider).ensureDefaults(defaultCollectionNames(AppLocalizations.of(context)));
    });
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final name = await showCollectionNameDialog(context, title: l10n.newCollection);
    if (name == null) return;
    final count = ref.read(collectionsProvider).length;
    ref.read(bookmarkActionsProvider).createCollection(name, bookmarkPalette[count % bookmarkPalette.length]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.bookmarksTitle),
          bottom: TabBar(tabs: [Tab(text: l10n.collectionsTab), Tab(text: l10n.historyTab)]),
        ),
        floatingActionButton: Builder(
          builder: (context) {
            final tabs = DefaultTabController.of(context);
            return ListenableBuilder(
              listenable: tabs,
              builder: (context, _) => tabs.index == 0
                  ? FloatingActionButton.extended(
                      onPressed: _create,
                      icon: const Icon(Icons.create_new_folder_outlined),
                      label: Text(l10n.newCollection),
                    )
                  : const SizedBox.shrink(),
            );
          },
        ),
        body: const TabBarView(children: [_Collections(), _History()]),
      ),
    );
  }
}

class _Collections extends ConsumerWidget {
  const _Collections();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final collections = ref.watch(collectionsProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        for (final c in collections)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(c.color),
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.bookmark_rounded, size: 20),
                ),
                title: Text(c.name),
                subtitle: Text(l10n.bookmarksCount(c.bookmarkCount)),
                trailing: CollectionMenu(collection: c),
                onTap: () => context.push(Routes.collection(c.id)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Rename / recolour / delete a collection.
class CollectionMenu extends ConsumerWidget {
  const CollectionMenu({super.key, required this.collection, this.onDeleted});

  final BookmarkCollection collection;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(bookmarkActionsProvider);
    return PopupMenuButton<String>(
      tooltip: l10n.more,
      onSelected: (v) async {
        switch (v) {
          case 'rename':
            final name = await showCollectionNameDialog(context, title: l10n.renameCollection, initial: collection.name);
            if (name != null) actions.updateCollection(collection.id, name: name);
          case 'color':
            final color = await showDialog<int>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(l10n.colorLabel),
                content: ColorPaletteRow(selected: collection.color, onSelected: (c) => Navigator.pop(context, c)),
              ),
            );
            if (color != null) actions.updateCollection(collection.id, color: color);
          case 'delete':
            final ok = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(l10n.deleteCollectionTitle(collection.name)),
                content: Text(l10n.deleteCollectionBody(collection.bookmarkCount)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(l10n.delete),
                  ),
                ],
              ),
            );
            if (ok == true) {
              actions.deleteCollection(collection.id);
              onDeleted?.call();
            }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text(l10n.renameCollection)),
        PopupMenuItem(value: 'color', child: Text(l10n.colorLabel)),
        PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
      ],
    );
  }
}

class _History extends ConsumerWidget {
  const _History();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(readingHistoryProvider);
    final repo = ref.watch(quranRepositoryProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.historyEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final e in history)
          ListTile(
            leading: Icon(Icons.history_rounded, color: context.reading.accent),
            title: Text('${repo.surah(e.ref.surah).nameTransliterated} ${e.ref}'),
            subtitle: Text(DateFormat.yMMMd(locale).add_jm().format(e.readAt)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.reader(e.ref.surah, ayah: e.ref.ayah)),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: TextButton.icon(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.clearHistoryTitle),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.clearAll)),
                    ],
                  ),
                );
                if (ok == true) {
                  ref.read(readingHistoryRepositoryProvider).clear();
                  ref.read(lastReadProvider.notifier).refresh();
                }
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(l10n.clearHistoryTitle),
            ),
          ),
        ),
      ],
    );
  }
}
