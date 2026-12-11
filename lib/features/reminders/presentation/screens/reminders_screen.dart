import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../../../prayer_times/presentation/widgets/prayer_labels.dart';
import '../../domain/reminder.dart';
import '../controllers/reminders_providers.dart';

String reminderKindLabel(AppLocalizations l10n, ReminderKind k) => switch (k) {
      ReminderKind.quranReading => l10n.reminderQuran,
      ReminderKind.dua => l10n.reminderDua,
      ReminderKind.memorization => l10n.reminderMemorization,
      ReminderKind.verse => l10n.reminderVerse,
      ReminderKind.custom => l10n.reminderCustom,
    };

IconData reminderKindIcon(ReminderKind k) => switch (k) {
      ReminderKind.quranReading => Icons.menu_book_rounded,
      ReminderKind.dua => Icons.volunteer_activism_outlined,
      ReminderKind.memorization => Icons.psychology_outlined,
      ReminderKind.verse => Icons.bookmark_rounded,
      ReminderKind.custom => Icons.alarm_rounded,
    };

/// Saves a reminder and re-plans notifications.
Future<void> saveReminder(WidgetRef ref, Reminder r) async {
  ref.read(remindersRepositoryProvider).save(r);
  ref.read(remindersRevisionProvider.notifier).bump();
  await ref.read(notificationSchedulerProvider).reschedule();
}

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reminders = ref.watch(remindersProvider);
    final alerts = ref.watch(prayerAlertsProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();

    String schedule(Reminder r) {
      final time = DateFormat.jm(locale).format(DateTime(2000, 1, 1, r.hour, r.minute));
      if (r.isOnce) return '${DateFormat.yMMMd(locale).format(r.date!)} · $time';
      if (r.isDaily) return '${l10n.everyDay} · $time';
      final days = (r.weekdays.toList()..sort())
          .map((d) => DateFormat.E(locale).format(DateTime(2024, 1, d))) // 2024-01-01 is a Monday
          .join(', ');
      return '$days · $time';
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showReminderEditor(context),
        icon: const Icon(Icons.add_alarm_rounded),
        label: Text(l10n.newReminder),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Card(
            child: ListTile(
              leading: Icon(Icons.access_time_rounded, color: context.reading.accent),
              title: Text(l10n.prayerNotifications),
              subtitle: Text(alerts.enabled.isEmpty
                  ? l10n.prayerAlertsOff
                  : [for (final p in alerts.enabled) prayerLabel(l10n, p)].join(', ')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(Routes.prayerSettings),
            ),
          ),
          const SizedBox(height: 12),
          if (reminders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.remindersEmpty, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            ),
          for (final r in reminders)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Icon(reminderKindIcon(r.kind), color: context.reading.accent),
                  title: Text(r.title),
                  subtitle: Text(schedule(r)),
                  onTap: () => showReminderEditor(context, existing: r),
                  trailing: Switch(
                    value: r.enabled,
                    onChanged: (v) async {
                      if (v && !await ref.read(notificationServiceProvider).requestPermission()) return;
                      await saveReminder(ref, r.copyWith(enabled: v));
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Create or edit a reminder. [initial] pre-fills a new one (e.g. a verse).
Future<void> showReminderEditor(BuildContext context, {Reminder? existing, Reminder? initial}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: _ReminderEditor(existing: existing, initial: initial),
      ),
    );

enum _Repeat { daily, weekdays, once }

class _ReminderEditor extends ConsumerStatefulWidget {
  const _ReminderEditor({this.existing, this.initial});

  final Reminder? existing;
  final Reminder? initial;

  @override
  ConsumerState<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends ConsumerState<_ReminderEditor> {
  late Reminder _r = widget.existing ??
      widget.initial ??
      const Reminder(id: 0, kind: ReminderKind.quranReading, title: '', hour: 20, minute: 0);
  late final _title = TextEditingController(text: _r.title);
  late final _body = TextEditingController(text: _r.body ?? '');
  late _Repeat _repeat = _r.isOnce ? _Repeat.once : (_r.isDaily ? _Repeat.daily : _Repeat.weekdays);
  bool _titleEdited = false;

  @override
  void initState() {
    super.initState();
    _titleEdited = _r.title.isNotEmpty;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _setKind(ReminderKind k) {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _r = _r.copyWith(kind: k);
      if (!_titleEdited) _title.text = reminderKindLabel(l10n, k);
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final granted = await ref.read(notificationServiceProvider).requestPermission();
    if (!mounted) return;
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.notificationPermissionDenied)));
    }
    final title = _title.text.trim().isEmpty ? reminderKindLabel(l10n, _r.kind) : _title.text.trim();
    final r = _r.copyWith(
      title: title,
      body: _body.text.trim(),
      weekdays: _repeat == _Repeat.weekdays ? _r.weekdays : const {},
      clearDate: _repeat != _Repeat.once,
      date: _repeat == _Repeat.once ? (_r.date ?? DateTime.now()) : null,
    );
    await saveReminder(ref, r);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (!_titleEdited && _title.text.isEmpty) _title.text = reminderKindLabel(l10n, _r.kind);
    final isEdit = widget.existing != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isEdit ? l10n.editReminder : l10n.newReminder, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ReminderKind.values)
                if (k != ReminderKind.verse || _r.kind == ReminderKind.verse)
                  ChoiceChip(
                    avatar: Icon(reminderKindIcon(k), size: 18),
                    label: Text(reminderKindLabel(l10n, k)),
                    selected: _r.kind == k,
                    onSelected: (_) => _setKind(k),
                  ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            onChanged: (_) => _titleEdited = true,
            decoration: InputDecoration(
              labelText: l10n.reminderTitleLabel,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _body,
            decoration: InputDecoration(
              labelText: l10n.reminderMessageLabel,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_rounded),
            title: Text(l10n.timeLabel),
            trailing: Text(
              DateFormat.jm(locale).format(DateTime(2000, 1, 1, _r.hour, _r.minute)),
              style: theme.textTheme.titleMedium,
            ),
            onTap: () async {
              final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: _r.hour, minute: _r.minute));
              if (t != null) setState(() => _r = _r.copyWith(hour: t.hour, minute: t.minute));
            },
          ),
          Text(l10n.repeatLabel.toUpperCase(), style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          SegmentedButton<_Repeat>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: _Repeat.daily, label: Text(l10n.everyDay)),
              ButtonSegment(value: _Repeat.weekdays, label: Text(l10n.someDays)),
              ButtonSegment(value: _Repeat.once, label: Text(l10n.once)),
            ],
            selected: {_repeat},
            onSelectionChanged: (s) => setState(() => _repeat = s.first),
          ),
          const SizedBox(height: 8),
          if (_repeat == _Repeat.weekdays)
            Wrap(
              spacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(DateFormat.E(locale).format(DateTime(2024, 1, d))),
                    selected: _r.weekdays.contains(d),
                    onSelected: (on) => setState(() => _r = _r.copyWith(
                          weekdays: on ? {..._r.weekdays, d} : ({..._r.weekdays}..remove(d)),
                        )),
                  ),
              ],
            ),
          if (_repeat == _Repeat.once)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(l10n.dateLabel),
              trailing: Text(DateFormat.yMMMd(locale).format(_r.date ?? DateTime.now())),
              onTap: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: _r.date ?? now,
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: now.add(const Duration(days: 365 * 2)),
                );
                if (d != null) setState(() => _r = _r.copyWith(date: d));
              },
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (isEdit)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                  onPressed: () async {
                    ref.read(remindersRepositoryProvider).delete(_r.id);
                    ref.read(remindersRevisionProvider.notifier).bump();
                    await ref.read(notificationSchedulerProvider).reschedule();
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.delete),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _repeat == _Repeat.weekdays && _r.weekdays.isEmpty ? null : _save,
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
