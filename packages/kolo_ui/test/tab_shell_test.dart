import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_ui/kolo_ui.dart';

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int index = 0;

  @override
  Widget build(BuildContext context) => KoloTabShell(
    tabs: const [
      (icon: Icons.home_rounded, label: 'Home', screen: Text('first')),
      (icon: Icons.list_rounded, label: 'List', screen: Text('second')),
    ],
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
  );
}

void main() {
  testWidgets('back returns to the first tab before leaving', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _Host()));
    await tester.tap(find.text('List'));
    await tester.pump();
    expect(find.text('second'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text('first'), findsOneWidget);
  });

  testWidgets('a wide window gets a rail instead of a bar', (tester) async {
    tester.view.physicalSize = const Size(900, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: _Host()));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a tab beside the rail sees only the width left for it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: _Host()));

    final rail = tester.getSize(find.byType(NavigationRail)).width;
    expect(
      MediaQuery.sizeOf(tester.element(find.text('first'))).width,
      900 - rail,
    );
  });

  for (final (name, width) in [('bar', 400.0), ('rail', 900.0)]) {
    testWidgets('a snackbar clears the button of the tab, with a $name', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: _Actions()));
      final tab = tester.element(find.text('home'));
      void expectClear() => expect(
        tester.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(const Key('action'))).top),
      );

      ScaffoldMessenger.of(
        tab,
      ).showSnackBar(const SnackBar(content: Text('from the tab')));
      await tester.pumpAndSettle();
      expectClear();

      await tester.drag(find.byType(SnackBar), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      Navigator.of(tab).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('pushed')),
        ),
      );
      await tester.pumpAndSettle();
      final pushed = tester.element(find.text('pushed'));
      ScaffoldMessenger.of(
        pushed,
      ).showSnackBar(const SnackBar(content: Text('from a pushed screen')));
      Navigator.pop(pushed);
      await tester.pumpAndSettle();
      expectClear();

      Navigator.of(tab).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('again')),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a tab ends at the keyboard, not a bar above it', (tester) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: _Actions()));

    expect(tester.getRect(find.byKey(const Key('action'))).bottom, 700 - 300);
  });

  testWidgets('a bottom action sits on the navigation bar', (tester) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: _Actions()));

    expect(
      tester.getRect(find.byKey(const Key('action'))).bottom,
      tester.getRect(find.byType(NavigationBar)).top,
    );
  });
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) => KoloTabShell(
    tabs: const [
      (
        icon: Icons.home_rounded,
        label: 'Home',
        screen: Scaffold(
          body: Text('home'),
          bottomNavigationBar: SafeArea(
            child: SizedBox(key: Key('action'), height: 60),
          ),
        ),
      ),
      (icon: Icons.list_rounded, label: 'List', screen: Scaffold()),
    ],
    selectedIndex: 0,
    onSelected: (_) {},
  );
}
