import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/database_providers.dart';
import '../../data/reminders_repository.dart';
import '../../domain/reminder.dart';

final remindersRepositoryProvider = Provider<RemindersRepository>(
  (ref) => RemindersRepository(ref.watch(userDatabaseProvider)),
);

class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final remindersRevisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

final remindersProvider = Provider.autoDispose<List<Reminder>>((ref) {
  ref.watch(remindersRevisionProvider);
  return ref.read(remindersRepositoryProvider).all();
});
