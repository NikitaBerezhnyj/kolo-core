import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_share/kolo_share.dart';
import 'package:kolo_ui/kolo_ui.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

class _Share extends SharePlatform {
  final shared = <ShareParams>[];
  var fails = false;

  @override
  Future<ShareResult> share(ShareParams params) async {
    if (fails) throw Exception('no share sheet');
    shared.add(params);
    return const ShareResult('', ShareResultStatus.success);
  }
}

void main() {
  final platform = _Share();
  setUpAll(() => SharePlatform.instance = platform);
  setUp(() {
    platform.shared.clear();
    platform.fails = false;
  });

  Future<void> tapShare(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [KoloLocalizations.delegate],
        home: KoloShareCardScreen(
          title: 'Card',
          fileName: 'ride',
          text: 'Look',
          card: SizedBox(width: 360, height: 360, child: Text('12 km')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Reading the pixels back needs real asynchronous work.
    await tester.runAsync(() async {
      await tester.tap(find.text('Share'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
  }

  testWidgets('shares the card as a PNG 1080 pixels wide', (tester) async {
    await tapShare(tester);

    final params = platform.shared.single;
    expect(params.fileNameOverrides, ['ride.png']);
    expect(params.text, 'Look');
    final png = await tester.runAsync(params.files!.single.readAsBytes);
    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
    expect(png.buffer.asByteData().getUint32(16), 1080);
  });

  testWidgets('says so when sharing fails', (tester) async {
    platform.fails = true;

    await tapShare(tester);

    expect(find.text("Couldn't prepare the image"), findsOneWidget);
  });
}
