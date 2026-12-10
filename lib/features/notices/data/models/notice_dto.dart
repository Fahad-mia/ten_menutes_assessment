import '../../domain/entities/notice.dart';

/// Translation between wire format and the immutable domain entity.
class NoticeDto {
  const NoticeDto(this.json);

  final Map<String, dynamic> json;

  Notice toDomain() => Notice(
        id: json['id'] as String,
        category: NoticeCategory.values.byName(json['category'] as String),
        titleEn: json['title_en'] as String,
        titleBn: json['title_bn'] as String,
        bodyEn: json['body_en'] as String,
        bodyBn: json['body_bn'] as String,
        publishedAt: json['published_at'] as String,
        isRead: json['is_read'] as bool,
        attachmentUrl: json['attachment_url'] as String?,
      );
}
