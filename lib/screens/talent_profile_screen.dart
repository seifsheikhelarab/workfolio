import 'package:flutter/material.dart';
import '../data/api_client.dart';
import '../widgets/common.dart';
import '../widgets/follow_button.dart';

class TalentProfile extends StatefulWidget {
  const TalentProfile({
    super.key,
    required this.name,
    required this.onMessage,
    required this.onBack,
  });

  final String name;
  final VoidCallback onMessage;
  final VoidCallback onBack;

  @override
  State<TalentProfile> createState() => _TalentProfileState();
}

class _TalentProfileState extends State<TalentProfile> {
  Map<String, dynamic>? _person;
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _portfolio = [];
  bool _isFollowing = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final search = await ApiClient.instance.freelancers(q: widget.name);
      final items = (search['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      if (items.isEmpty) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'This profile could not be found.';
          });
        }
        return;
      }
      final match = items.firstWhere(
        (item) =>
            (item['user'] as Map<String, dynamic>?)?['name'] == widget.name,
        orElse: () => items.first,
      );
      final id = (match['user'] as Map<String, dynamic>)['id'] as String;
      final detail = await ApiClient.instance.publicProfile(id);
      if (!mounted) return;
      setState(() {
        _person = detail['user'] as Map<String, dynamic>?;
        _profile = detail['profile'] as Map<String, dynamic>?;
        _portfolio = (detail['portfolio'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
        _isFollowing = detail['isFollowing'] as bool? ?? false;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not load this profile.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _person?['name'] as String? ?? widget.name;
    final headline = _profile?['headline'] as String? ?? '';
    final location = _profile?['location'] as String? ?? '';
    final availability = _profile?['availability'] as String? ?? '';
    final bio = _profile?['bio'] as String? ?? '';
    final skills = (_profile?['skills'] as List<dynamic>? ?? const [])
        .cast<String>();
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return PageFrame(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(Icons.arrow_back),
              label: const AppText('Back to talent'),
            ),
          ),
          const SizedBox(height: 8),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            )
          else if (_error != null)
            CardBox(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: AppText(_error!),
              ),
            )
          else ...[
            CardBox(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Avatar(initials: initials.isEmpty ? 'WF' : initials, size: 82),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                fontFamily: displayFont,
                                fontFamilyFallback: const ['Roboto', 'Arial'],
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? canvas
                                    : navy),
                              ),
                            ),
                            const SizedBox(height: 3),
                            AppText(
                              headline,
                              style: TextStyle(
                                fontSize: 15,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? canvas
                                    : ink),
                              ),
                            ),
                            const SizedBox(height: 8),
                            AppText(
                              [location, availability]
                                  .where((value) => value.isNotEmpty)
                                  .join('  ·  '),
                              style: TextStyle(
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? orange
                                    : Colors.black54),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (availability.isNotEmpty)
                        Chip(label: AppText(availability)),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      'About',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                        color:
                            (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      bio.isEmpty ? 'No bio yet.' : bio,
                      style: TextStyle(
                        height: 1.55,
                        color:
                            (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : ink),
                      ),
                    ),
                  ),
                  if (skills.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        'Skills',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          fontFamily: displayFont,
                          fontFamilyFallback: const ['Roboto', 'Arial'],
                          color:
                              (Theme.of(context).brightness ==
                                  Brightness.dark
                              ? canvas
                              : navy),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [for (final skill in skills) Tag(skill)],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: widget.onMessage,
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const AppText('Message'),
                      ),
                      if ((_person?['id'] as String? ?? '').isNotEmpty)
                        FollowButton(
                          userId: _person?['id'] as String? ?? '',
                          initiallyFollowing: _isFollowing,
                        ),
                      OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.bookmark_border),
                        label: const AppText('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'Selected work',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: displayFont,
                      fontFamilyFallback: const ['Roboto', 'Arial'],
                      color:
                          (Theme.of(context).brightness == Brightness.dark
                          ? canvas
                          : navy),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_portfolio.isEmpty)
                    const AppText('No portfolio work yet.')
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final entry in _portfolio)
                          Container(
                            width: 220,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: sky.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  color: sky,
                                  size: 26,
                                ),
                                const SizedBox(height: 8),
                                AppText(
                                  entry['title'] as String? ?? 'Untitled',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if ((entry['description'] as String? ??
                                        '')
                                    .isNotEmpty)
                                  AppText(
                                    entry['description'] as String,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
