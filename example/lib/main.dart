import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import 'gallery.dart';

void main() => runKoloApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  var _app = GallerySeed.journi;

  @override
  Widget build(BuildContext context) => KoloApp(
    title: 'Kolo Gallery',
    seed: _app.seed,
    home: GalleryScreen(app: _app, onApp: (app) => setState(() => _app = app)),
  );
}
