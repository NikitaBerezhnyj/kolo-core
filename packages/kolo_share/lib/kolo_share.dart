import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:kolo_ui/kolo_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the system share sheet with [bytes] as a file called [name].
Future<void> koloShareFile({
  required String name,
  required Uint8List bytes,
  required String mimeType,
  String? text,
  Rect? origin,
}) => SharePlus.instance.share(
  ShareParams(
    files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
    fileNameOverrides: [name],
    text: text,
    sharePositionOrigin: origin,
  ),
);

/// Shows [card] as it will look and shares it as a PNG, with [text] beside it.
/// The card is captured with the theme around it, so wrap it in a [Theme] to
/// fix its look.
class KoloShareCardScreen extends StatefulWidget {
  const KoloShareCardScreen({
    super.key,
    required this.title,
    required this.card,
    required this.fileName,
    this.text,
  });

  final String title;
  final Widget card;

  /// Without the extension.
  final String fileName;
  final String? text;

  @override
  State<KoloShareCardScreen> createState() => _KoloShareCardScreenState();
}

class _KoloShareCardScreenState extends State<KoloShareCardScreen> {
  static const _imageWidth = 1080.0;

  final _boundaryKey = GlobalKey();
  var _busy = false;

  Future<Uint8List> _capture() async {
    final boundary =
        _boundaryKey.currentContext!.findRenderObject()
            as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: _imageWidth / boundary.size.width,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);

    try {
      // iPad anchors the share sheet to this rectangle.
      final box = context.findRenderObject() as RenderBox;
      final origin = box.localToGlobal(Offset.zero) & box.size;

      await koloShareFile(
        name: '${widget.fileName}.png',
        bytes: await _capture(),
        mimeType: 'image/png',
        text: widget.text,
        origin: origin,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(KoloLocalizations.of(context).shareImageError)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: KoloAppBar(title: widget.title),
    bottomNavigationBar: KoloBottomAction(
      icon: Icons.adaptive.share_rounded,
      label: KoloLocalizations.of(context).share,
      onPressed: _busy ? null : _share,
    ),
    body: Padding(
      padding: const EdgeInsets.all(KoloSpace.md),
      child: Center(
        child: ClipRRect(
          borderRadius: KoloRadius.container,
          child: FittedBox(
            child: RepaintBoundary(key: _boundaryKey, child: widget.card),
          ),
        ),
      ),
    ),
  );
}
