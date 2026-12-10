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
}
