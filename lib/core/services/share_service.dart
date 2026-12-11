import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// System share sheet and external links, behind an interface so tests can
/// observe them.
abstract interface class ShareService {
  Future<void> shareText(String text, {String? subject});

  /// Opens [uri] outside the app (browser, YouTube, podcast app). Returns
  /// false when nothing can open it.
  Future<bool> openExternal(Uri uri);
}

class SystemShareService implements ShareService {
  const SystemShareService();

  @override
  Future<void> shareText(String text, {String? subject}) =>
      SharePlus.instance.share(ShareParams(text: text, subject: subject));

  @override
  Future<bool> openExternal(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

final shareServiceProvider = Provider<ShareService>((ref) => const SystemShareService());
