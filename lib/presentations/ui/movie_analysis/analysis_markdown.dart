// lib/presentations/ui/movie_analysis/analysis_markdown.dart
// Gemini çıktısındaki basit markdown'ı (### başlık, paragraf, - liste,
// 1. liste, **kalın**, *italik*) ekstra paket kullanmadan gösterir.
import 'package:flutter/material.dart';

import '../../../app/theme/theme_extensions.dart';

class AnalysisMarkdown extends StatelessWidget {
  const AnalysisMarkdown({super.key, required this.text});

  final String text;

  static final RegExp _heading = RegExp(r'^(#{1,6})\s+(.*)$');
  static final RegExp _bullet = RegExp(r'^[-*•]\s+(.*)$');
  static final RegExp _numbered = RegExp(r'^(\d+)[.)]\s+(.*)$');
  static final RegExp _inline = RegExp(
    r'\*\*(.+?)\*\*|__(.+?)__|\*(.+?)\*',
  );

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    final paragraph = <String>[];

    void flushParagraph() {
      if (paragraph.isEmpty) return;
      blocks.add(_paragraph(context, paragraph.join(' ')));
      paragraph.clear();
    }

    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        flushParagraph();
        continue;
      }
      final h = _heading.firstMatch(line);
      if (h != null) {
        flushParagraph();
        blocks.add(_headingBlock(context, h.group(2)!, level: h.group(1)!.length));
        continue;
      }
      final b = _bullet.firstMatch(line);
      if (b != null) {
        flushParagraph();
        blocks.add(_listItem(context, '•', b.group(1)!));
        continue;
      }
      final n = _numbered.firstMatch(line);
      if (n != null) {
        flushParagraph();
        blocks.add(_listItem(context, '${n.group(1)}.', n.group(2)!));
        continue;
      }
      paragraph.add(line);
    }
    flushParagraph();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }

  TextStyle _bodyStyle(BuildContext context) => TextStyle(
    fontSize: 15,
    height: 1.55,
    color: context.scheme.onSurface,
  );

  Widget _headingBlock(BuildContext context, String content, {required int level}) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: SelectableText.rich(
        TextSpan(
          children: _spans(
            content,
            TextStyle(
              fontSize: level <= 2 ? 20 : 17,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: context.scheme.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _paragraph(BuildContext context, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SelectableText.rich(
        TextSpan(children: _spans(content, _bodyStyle(context))),
      ),
    );
  }

  Widget _listItem(BuildContext context, String marker, String content) {
    final style = _bodyStyle(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Text(
              marker,
              style: style.copyWith(color: context.scheme.primary),
            ),
          ),
          Expanded(
            child: SelectableText.rich(
              TextSpan(children: _spans(content, style)),
            ),
          ),
        ],
      ),
    );
  }

  /// **kalın** ve *italik* biçimlerini TextSpan'lara çevirir.
  List<InlineSpan> _spans(String content, TextStyle base) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _inline.allMatches(content)) {
      if (m.start > last) {
        spans.add(TextSpan(text: content.substring(last, m.start), style: base));
      }
      final bold = m.group(1) ?? m.group(2);
      if (bold != null) {
        spans.add(
          TextSpan(
            text: bold,
            style: base.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: m.group(3),
            style: base.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }
      last = m.end;
    }
    if (last < content.length) {
      spans.add(TextSpan(text: content.substring(last), style: base));
    }
    return spans;
  }
}
