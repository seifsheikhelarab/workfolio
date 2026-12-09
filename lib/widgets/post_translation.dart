import 'package:flutter/material.dart';

import 'localized_text.dart';

/// Displays user-authored copy verbatim and offers an Arabic translation when
/// one is available for the post. Names and company names are never translated.
class PostTranslation extends StatefulWidget {
  const PostTranslation({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<PostTranslation> createState() => _PostTranslationState();
}

class _PostTranslationState extends State<PostTranslation> {
  bool _showTranslation = false;

  String? get _translation => _arabicPostTranslations[widget.text.trim()];

  @override
  Widget build(BuildContext context) {
    final translation = _translation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.text, style: widget.style, textAlign: TextAlign.start),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () =>
                setState(() => _showTranslation = !_showTranslation),
            icon: const Icon(Icons.translate, size: 17),
            label: Text(
              appString(
                context,
                _showTranslation ? 'Hide translation' : 'Show translation',
              ),
            ),
          ),
        ),
        if (_showTranslation)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
            child: Text(
              translation ??
                  appString(
                      context, 'Translation is unavailable for this post.'),
              style: widget.style?.copyWith(fontStyle: FontStyle.italic) ??
                  const TextStyle(fontStyle: FontStyle.italic),
              textAlign: TextAlign.start,
            ),
          ),
      ],
    );
  }
}

const Map<String, String> _arabicPostTranslations = {
  'A little look at a brand refresh I wrapped up this week ✨ The goal was to make a neighborhood coffee shop feel warm, familiar, and just a bit unexpected.':
      'لمحة عن تحديث هوية أنجزته هذا الأسبوع ✨ كان الهدف منح مقهى الحي طابعًا دافئًا وأليفًا ومميزًا.',
  'We’re looking for a creative mind to help us shape the visual identity of our new product. Remote and flexible. Know someone great?':
      'نبحث عن مبدع يساعدنا في تصميم الهوية البصرية لمنتجنا الجديد. العمل عن بُعد وبمرونة. هل تعرف شخصًا مناسبًا؟',
};
