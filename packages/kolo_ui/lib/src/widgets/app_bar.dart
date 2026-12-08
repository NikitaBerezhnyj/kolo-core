import 'package:flutter/material.dart';

/// The header of every screen. A home screen passes its app's [mark]; a pushed
/// screen passes only a title and gets the back button from the navigator.
class KoloAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KoloAppBar({
    super.key,
    required this.title,
    this.mark,
    this.actions = const [],
  });

  final String title;
  final Widget? mark;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final text = Text(title, overflow: TextOverflow.ellipsis);
    return AppBar(
      title: mark == null
          ? text
          : Row(
              children: [
                ExcludeSemantics(
                  child: ClipOval(
                    child: SizedBox.square(dimension: 32, child: mark),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(child: text),
              ],
            ),
      actions: [...actions, const SizedBox(width: 4)],
    );
  }
}
