import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_backup/kolo_backup.dart';

const _backup = KoloBackup(format: 'app-backup', version: 2);

final class _File extends PlatformFile {
  _File(this.content);

  final String content;

  @override
  Future<Uint8List> readAsBytes() async => utf8.encode(content);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends FilePickerPlatform {
  PlatformFile? file;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => file;
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePickerPlatform.instance = picker);
  setUp(() => picker.file = null);

  test('reads back the data it wrote', () {
    final data = {
      'entries': [
        {'text': 'Привіт'},
      ],
    };

    expect(_backup.decode(_backup.encode(data)), data);
  });

  test('rejects anything but its own format and version', () {
    for (final source in [
      'not json',
      '[]',
      '{}',
      '{"format":"other","version":2,"data":{}}',
      '{"format":"app-backup","version":1,"data":{}}',
      '{"format":"app-backup","version":2,"data":[]}',
    ]) {
      expect(() => _backup.decode(source), throwsFormatException);
    }
  });

  test('picking nothing gives null', () async {
    expect(await _backup.pick(), isNull);
  });

  test('picking a backup gives its data', () async {
    picker.file = _File(_backup.encode({'a': 1}));

    expect(await _backup.pick(), {'a': 1});
  });
}
