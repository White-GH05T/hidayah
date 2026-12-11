import 'package:meta/meta.dart';

enum BayanKind { audio, video, reading }

/// A lecture or reading the user saved. Bayan content is never bundled or
/// generated: items come from the user or, later, a verified provider.
@immutable
class BayanItem {
  const BayanItem({
    required this.id,
    required this.topic,
    required this.kind,
    required this.title,
    this.speaker,
    this.url,
    this.notes,
    this.savedForLater = false,
    this.bookmarked = false,
    this.updatedAt,
  });

  final int id;
  final String topic;
  final BayanKind kind;
  final String title;
  final String? speaker;
  final String? url;
  final String? notes;
  final bool savedForLater;
  final bool bookmarked;
  final DateTime? updatedAt;

  Uri? get uri {
    final u = url == null ? null : Uri.tryParse(url!.trim());
    return u != null && (u.scheme == 'https' || u.scheme == 'http') && u.host.isNotEmpty ? u : null;
  }

  BayanItem copyWith({
    String? topic,
    BayanKind? kind,
    String? title,
    String? speaker,
    String? url,
    String? notes,
    bool? savedForLater,
    bool? bookmarked,
  }) =>
      BayanItem(
        id: id,
        topic: topic ?? this.topic,
        kind: kind ?? this.kind,
        title: title ?? this.title,
        speaker: speaker ?? this.speaker,
        url: url ?? this.url,
        notes: notes ?? this.notes,
        savedForLater: savedForLater ?? this.savedForLater,
        bookmarked: bookmarked ?? this.bookmarked,
        updatedAt: updatedAt,
      );
}

/// Where lectures come from. The app ships with the user's own library; a
/// verified educational provider can be added as another source without
/// changing the screens.
abstract interface class BayanSource {
  String get id;
  List<BayanItem> items({String? topic, String query = ''});
}
