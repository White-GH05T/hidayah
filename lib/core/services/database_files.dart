// Opens the app databases: FFI SQLite on Android/iOS, WebAssembly SQLite in
// the browser. Both expose the same `DatabaseFiles` API.
export 'database_files_io.dart' if (dart.library.js_interop) 'database_files_web.dart';
