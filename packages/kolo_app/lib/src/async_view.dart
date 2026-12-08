import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_ui/kolo_ui.dart';

/// The three faces of an [AsyncValue]: the content's skeleton while [loading],
/// a retry when it failed, then [data].
class KoloAsyncView<T> extends StatelessWidget {
  const KoloAsyncView({
    super.key,
    required this.value,
    required this.loading,
    required this.data,
    required this.onRetry,
    this.errorMessage,
    this.stateHeight,
  });

  final AsyncValue<T> value;
  final Widget loading;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final String? errorMessage;

  /// Holds loading and error to the height of the content, inside a scroll view.
  final double? stateHeight;

  @override
  Widget build(BuildContext context) => value.when(
    loading: () => _frame(loading),
    error: (error, stack) {
      debugPrint('KoloAsyncView: $error\n$stack');
      return _frame(KoloErrorState(message: errorMessage, onRetry: onRetry));
    },
    data: data,
  );

  Widget _frame(Widget child) =>
      stateHeight == null ? child : SizedBox(height: stateHeight, child: child);
}
