import 'package:flutter/material.dart';

import '../data/api_client.dart';
import 'localized_text.dart';

/// Displays user-authored copy verbatim and offers a server translation.
///
/// Names and company names are never translated: only the post body is sent
/// to `POST /api/v1/posts/{id}/translate`.
class PostTranslation extends StatefulWidget {
  const PostTranslation({
    super.key,
    required this.postId,
    required this.text,
    this.style,
  });

  final String postId;
  final String text;
  final TextStyle? style;

  @override
  State<PostTranslation> createState() => _PostTranslationState();
}

class _PostTranslationState extends State<PostTranslation> {
  bool _showTranslation = false;
  bool _loading = false;
  String? _translation;
  String? _error;

  String get _targetLanguage =>
      Localizations.localeOf(context).languageCode == 'ar' ? 'en' : 'ar';

  Future<void> _toggleTranslation() async {
    if (_showTranslation) {
      setState(() => _showTranslation = false);
      return;
    }
    if (_translation != null) {
      setState(() => _showTranslation = true);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.translatePost(
        widget.postId,
        _targetLanguage,
      );
      if (!mounted) return;
      setState(() {
        _translation = data['translatedText'] as String? ?? '';
        _showTranslation = true;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = appString(
          context,
          'Translation is unavailable for this post.',
        );
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final translated = _translation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.text, style: widget.style, textAlign: TextAlign.start),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _loading ? null : _toggleTranslation,
            icon: _loading
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.translate, size: 17),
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
              translated == null || translated.isEmpty
                  ? appString(
                      context,
                      'Translation is unavailable for this post.',
                    )
                  : translated,
              style:
                  widget.style?.copyWith(fontStyle: FontStyle.italic) ??
                  const TextStyle(fontStyle: FontStyle.italic),
              textAlign: TextAlign.start,
            ),
          ),
        if (_error != null && !_showTranslation)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
            child: Text(
              _error!,
              style: const TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ),
      ],
    );
  }
}
