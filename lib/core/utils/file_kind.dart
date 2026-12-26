import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// What a page type looks like in lists.
enum FileKind {
  shura('shurapage', 'kind_page'),
  drive('drive_page', 'kind_drive'),
  word('word_page', 'kind_word'),
  excel('excel_page', 'kind_excel'),
  slides('powerpoint_page', 'kind_slides'),
  pdf('pdf_page', 'kind_pdf'),
  archive('zip_page', 'kind_archive'),
  audio('audio_page', 'kind_audio'),
  image('image_page', 'kind_image'),
  video('video_page', 'kind_video'),
  publisher('publisher_page', 'kind_file'),
  access('access_page', 'kind_file'),
  other('other_page', 'kind_file'),
  folder('shura-folder', 'kind_folder');

  const FileKind(this.icon, this.labelKey);
  final String icon;
  final String labelKey;

  String get asset => 'assets/shura_icons/$icon.svg';

  static FileKind of(String? type) {
    final t = (type ?? '').toLowerCase();
    switch (t) {
      case 'text' || 'p':
        return shura;
      case 'googledrive':
        return drive;
      case 'doc' || 'docx' || 'rtf':
        return word;
      case 'xlsx' || 'xls' || 'xml' || 'csv':
        return excel;
      case 'pptx' || 'ppt' || 'pptm' || 'pot':
        return slides;
      case 'pdf':
        return pdf;
      case 'zip' || 'rar' || 'iso' || 'ios' || 'jar' || 'tar' || 'gzip' || '7z':
        return archive;
      case 'mp3' || 'm4a' || 'wav' || 'flac' || 'aac' || 'wma':
        return audio;
      case 'png' || 'jpeg' || 'jpg' || 'jpe' || 'gif' || 'jfif' || 'tiff' || 'svg' || 'webp' || 'heic':
        return image;
      case 'mp4' || 'vob' || 'avi' || 'ogg' || 'ogv' || 'mov' || 'mpeg' || 'mpg' || 'm4v':
        return video;
      case 'pub':
        return publisher;
      case 'accdb' || 'mdb' || 'accdt':
        return access;
      case 'f':
        return folder;
      default:
        return other;
    }
  }

  (Color tint, Color wash) colors(Palette p) => switch (this) {
        shura => (p.brand, p.brandWash),
        folder => (p.gold, p.goldWash),
        word || drive => (p.sky, p.skyWash),
        excel => (p.brandDeep, p.brandWash),
        slides || pdf => (p.rose, p.roseWash),
        image || video || audio => (const Color(0xFF8C6BC4), p.isDark ? const Color(0xFF2A2238) : const Color(0xFFEDE6F7)),
        _ => (p.inkSoft, p.sunk),
      };
}
