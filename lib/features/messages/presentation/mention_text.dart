import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../tasks/data/task_models.dart';
import '../application/mentions.dart';
import '../data/message_models.dart';

class MentionText extends StatefulWidget {
  const MentionText({super.key, required this.parts, required this.style, this.onUser, this.onTask, this.onDoc, this.textAlign});

  final List<MessagePart> parts;
  final TextStyle style;
  final ValueChanged<Person>? onUser;
  final ValueChanged<MentionedTask>? onTask;
  final ValueChanged<MentionedDocument>? onDoc;
  final TextAlign? textAlign;

  @override
  State<MentionText> createState() => _MentionTextState();
}

class _MentionTextState extends State<MentionText> {
  final List<TapGestureRecognizer> _recognizers = [];

  void _clear() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  TapGestureRecognizer _tap(VoidCallback? action) {
    final r = TapGestureRecognizer()..onTap = action;
    _recognizers.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final c = context.colors;
    final link = widget.style.copyWith(color: c.accentSoft, fontWeight: FontWeight.w600);
    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [
          for (final part in widget.parts)
            switch (part.kind) {
              PartKind.text => TextSpan(text: part.text),
              PartKind.user => TextSpan(text: part.text, style: link, recognizer: _tap(widget.onUser == null ? null : () => widget.onUser!(part.user!))),
              PartKind.task => TextSpan(text: part.text, style: link, recognizer: _tap(widget.onTask == null ? null : () => widget.onTask!(part.task!))),
              PartKind.doc => TextSpan(text: part.text, style: link, recognizer: _tap(widget.onDoc == null ? null : () => widget.onDoc!(part.doc!))),
            },
        ],
      ),
      textAlign: widget.textAlign,
    );
  }
}
