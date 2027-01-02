import 'package:material_ui/material_ui.dart';

/// Where a dialog that scrolls as a whole has its [actions]: under its words, or at a large
/// text size in a low window, which the buttons alone can fill, at their end.
///
/// By the window, not by what the keyboard leaves of it: a field would lose the keyboard
/// as it comes up.
({Widget? content, List<Widget>? actions}) dialogParts(
  BuildContext context, {
  Widget? content,
  List<Widget>? actions,
}) {
  if (actions == null || actions.isEmpty) {
    return (content: content, actions: actions);
  }
  final low =
      MediaQuery.textScalerOf(context).scale(1) > 1.3 &&
      MediaQuery.sizeOf(context).height < 480;
  if (!low && content == null) return (content: null, actions: actions);
  return (
    // The same place for the content either way: a field keeps what is typed as the phone
    // is turned.
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?content,
        if (low) ...[
          const SizedBox(height: 24),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: 8,
            children: actions,
          ),
        ],
      ],
    ),
    actions: low ? null : actions,
  );
}
