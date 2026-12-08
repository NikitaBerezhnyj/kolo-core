import 'package:flutter/material.dart';

/// The header of every screen. A home screen passes its app's [mark]; a pushed
/// screen passes only a title and gets the back button from the navigator.
/// [content] takes the title's place, for a search field.
class KoloAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KoloAppBar({
    super.key,
    this.title,
    this.mark,
    this.content,
    this.actions = const [],
  }) : assert(content == null || (title == null && mark == null)),
       assert(mark == null || title != null);

  final String? title;
  final Widget? mark;
  final Widget? content;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final text = title == null
        ? null
        : Text(title!, overflow: TextOverflow.ellipsis);
    return AppBar(
      titleSpacing: content == null ? null : 0,
      title: mark == null
          ? content ?? text
          : Row(
              children: [
                ExcludeSemantics(
                  child: ClipOval(
                    child: SizedBox.square(dimension: 32, child: mark),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(child: text!),
              ],
            ),
      actions: [...actions, const SizedBox(width: 4)],
    );
  }
}
