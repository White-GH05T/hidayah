/// Platform-neutral SQLite API.
///
/// The app talks to SQLite only through `package:sqlite3/common.dart`, so the
/// same repositories run on Android/iOS (FFI, see `database_files_io.dart`)
/// and in the browser (WebAssembly, see `database_files_web.dart`).
library;

import 'package:sqlite3/common.dart';

export 'package:sqlite3/common.dart';

typedef Database = CommonDatabase;
