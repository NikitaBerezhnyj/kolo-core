import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:kolo_share/kolo_share.dart';

export 'package:kolo_share/kolo_share.dart';

/// An app's backup file: JSON that names the app and the version of [data]'s
/// layout. The app decides what goes into the data and how it is restored.
class KoloBackup {
  const KoloBackup({required this.format, required this.version});

  /// Such as `journi-backup`. Also the start of the file name.
  final String format;
  final int version;

  String encode(Map<String, Object?> data) => const JsonEncoder.withIndent(
    '  ',
  ).convert({'format': format, 'version': version, 'data': data});

  /// Throws [FormatException] unless [source] is a backup with this [format]
  /// and [version].
  Map<String, dynamic> decode(String source) {
    final json = jsonDecode(source);
    if (json case {
      'format': final String f,
      'version': final int v,
      'data': final Map<String, dynamic> data,
    } when f == format && v == version) {
      return data;
    }
    throw FormatException('Not a $format file');
  }

  Future<void> share(Map<String, Object?> data) {
    final day = DateTime.now().toIso8601String().substring(0, 10);
    return koloShareFile(
      name: '$format-$day.json',
      bytes: utf8.encode(encode(data)),
      mimeType: 'application/json',
    );
  }

  /// Asks for a file and returns its data, or null when nothing was picked.
  /// Throws [FormatException] like [decode].
  Future<Map<String, dynamic>?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (file == null) return null;
    return decode(utf8.decode(await file.readAsBytes()));
  }
}
