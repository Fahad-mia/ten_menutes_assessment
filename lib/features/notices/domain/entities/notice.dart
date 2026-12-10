enum NoticeCategory { general, classes, exams }

/// Immutable domain entity. No Flutter or package dependencies.
class Notice {
  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.attachmentUrl,
  });

  final String id;
  final NoticeCategory category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;
  final String? attachmentUrl;

  // Distinguish an omitted argument from an explicit null.
  static const _unchanged = Object();

  Notice copyWith({
    String? id,
    NoticeCategory? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    String? publishedAt,
    bool? isRead,
    Object? attachmentUrl = _unchanged,
  }) => Notice(
    id: id ?? this.id,
    category: category ?? this.category,
    titleEn: titleEn ?? this.titleEn,
    titleBn: titleBn ?? this.titleBn,
    bodyEn: bodyEn ?? this.bodyEn,
    bodyBn: bodyBn ?? this.bodyBn,
    publishedAt: publishedAt ?? this.publishedAt,
    isRead: isRead ?? this.isRead,
    attachmentUrl: identical(attachmentUrl, _unchanged)
        ? this.attachmentUrl
        : attachmentUrl as String?,
  );

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;

  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Notice &&
          id == other.id &&
          category == other.category &&
          titleEn == other.titleEn &&
          titleBn == other.titleBn &&
          bodyEn == other.bodyEn &&
          bodyBn == other.bodyBn &&
          publishedAt == other.publishedAt &&
          isRead == other.isRead &&
          attachmentUrl == other.attachmentUrl;

  @override
  int get hashCode => Object.hash(
    id,
    category,
    titleEn,
    titleBn,
    bodyEn,
    bodyBn,
    publishedAt,
    isRead,
    attachmentUrl,
  );
}
