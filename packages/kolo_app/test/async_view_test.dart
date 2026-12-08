import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';

void main() {
  testWidgets('shows loading, then the failure with retry, then data', (
    tester,
  ) async {
    var retries = 0;
    Future<void> show(AsyncValue<String> value) => tester.pumpWidget(
      MaterialApp(
        theme: koloTheme(seed: Colors.indigo, brightness: Brightness.light),
        localizationsDelegates: const [KoloLocalizations.delegate],
        home: KoloAsyncView(
          value: value,
          loading: const Text('skeleton'),
          data: Text.new,
          onRetry: () => retries++,
        ),
      ),
    );

    await show(const AsyncLoading());
    expect(find.text('skeleton'), findsOneWidget);

    await show(AsyncError('broken', StackTrace.empty));
    await tester.tap(find.text('Try again'));
    expect(retries, 1);

    await show(const AsyncData('ride'));
    expect(find.text('ride'), findsOneWidget);
  });
}
