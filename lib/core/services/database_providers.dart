import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hidayah/core/services/sql.dart';

/// Opened in `main()` (behind the native splash) and injected here.
final quranDatabaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError('quranDatabaseProvider must be overridden'),
);

final userDatabaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError('userDatabaseProvider must be overridden'),
);
