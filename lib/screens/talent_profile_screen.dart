import 'package:material_ui/material_ui.dart';
import '../data/api_client.dart';
import '../widgets/common.dart';
import '../widgets/follow_button.dart';
import 'project_workspace_screen.dart';

class TalentProfile extends StatefulWidget {
  const TalentProfile({
    super.key,
    this.userId = '',
    this.name,
    required this.onMessage,
    required this.onBack,
  });

  final String userId;
  final String? name;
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
  bool _isSaved = false;
  bool _blocked = false;
  double _rating = 0;
  int _ratingCount = 0;
  bool _loading = true;
  String? _error;
  final _reportReason = TextEditingController();
  final _reviewBody = TextEditingController();

  String get _userId => _person?['id'] as String? ?? widget.userId;

  @override
  void dispose() {
    _reportReason.dispose();
    _reviewBody.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.userId.isEmpty) {
      _person = {'id': '', 'name': widget.name ?? 'Profile'};
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final detail = await ApiClient.instance.publicProfile(widget.userId);
      if (!mounted) return;
      setState(() {
        _person = detail['user'] as Map<String, dynamic>?;
        _profile = detail['profile'] as Map<String, dynamic>?;
        _portfolio = (detail['portfolio'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
        _isFollowing = detail['isFollowing'] as bool? ?? false;
        _isSaved = detail['isSaved'] as bool? ?? false;
        _rating = (detail['rating'] as num?)?.toDouble() ?? 0;
        _ratingCount = (detail['ratingCount'] as num?)?.toInt() ?? 0;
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
          _error = context.l10n.noticeCouldNotLoadProfile;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Future<void> _toggleSave() async {
    if (_userId.isEmpty) return;
    try {
      final data = await ApiClient.instance.toggleProfileSave(_userId);
      if (!mounted) return;
      setState(() => _isSaved = data['saved'] as bool? ?? !_isSaved);
      _showMessage(_isSaved ? 'Profile saved' : 'Profile removed from saved');
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
    }
  }

  Future<void> _toggleBlock() async {
    if (_userId.isEmpty) return;
    try {
      final data = _blocked
          ? await ApiClient.instance.unblockProfile(_userId)
          : await ApiClient.instance.blockProfile(_userId);
      if (!mounted) return;
      setState(() => _blocked = data['blocked'] as bool? ?? !_blocked);
      _showMessage(_blocked ? 'User blocked' : 'User unblocked');
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
    }
  }

  Future<void> _report() async {
    if (_userId.isEmpty) return;
    _reportReason.clear();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.profilereportThisProfile),
        content: TextField(
          controller: _reportReason,
          autofocus: true,
          maxLines: 3,
          maxLength: 500,
          decoration: InputDecoration(
            labelText: context.l10n.profileWhatIsTheProblem,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _reportReason.text.trim()),
            child: AppText(context.l10n.messagesreport),
          ),
        ],
      ),
    );
    if (reason == null) return;
    try {
      await ApiClient.instance.reportProfile(_userId, reason);
      if (mounted) _showMessage('Report submitted for review');
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
    }
  }

  Future<void> _review() async {
    if (_userId.isEmpty) return;
    var rating = 5;
    _reviewBody.clear();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText(context.l10n.profilerateThisTalent),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (var star = 1; star <= 5; star++)
                    IconButton(
                      tooltip: '$star',
                      onPressed: () => setDialogState(() => rating = star),
                      icon: Icon(
                        star <= rating ? Icons.star : Icons.star_border,
                        color: orange,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: _reviewBody,
                maxLines: 3,
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: context.l10n.profileShareExperienceOptional,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: AppText(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: AppText(context.l10n.profilesubmitReview),
            ),
          ],
        ),
      ),
    );
    final body = _reviewBody.text.trim();
    if (submitted != true) return;
    try {
      await ApiClient.instance.reviewProfile(
        _userId,
        rating: rating,
        body: body,
      );
      await _load();
      if (mounted) _showMessage('Thanks for your review');
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = (_person?['name'] as String?) ?? widget.name ?? 'Profile';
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
              label: AppText(context.l10n.profilebackToTalent),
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
                      Avatar(
                        initials: initials.isEmpty ? 'WF' : initials,
                        size: 82,
                      ),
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
                                  .join('  ┬╖  '),
                              style: TextStyle(
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? orange
                                    : Colors.black54),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                AppText(
                                  _ratingCount == 0
                                      ? context.l10n.talentNoReviewsYet
                                      : context.l10n.talentReviewSummary(
                                          _rating.toStringAsFixed(1),
                                          _ratingCount,
                                        ),
                                ),
                              ],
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
                      context.l10n.profileabout,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                        color: (Theme.of(context).brightness == Brightness.dark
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
                        color: (Theme.of(context).brightness == Brightness.dark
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
                        context.l10n.profileskills,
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
                        label: AppText(context.l10n.message),
                      ),
                      if ((_person?['id'] as String? ?? '').isNotEmpty ||
                          widget.name != null)
                        FollowButton(
                          userId: _person?['id'] as String? ?? '',
                          initiallyFollowing: _isFollowing,
                        ),
                      FilledButton.tonalIcon(
                        onPressed: () => showOfferDraft(
                          context,
                          recipientId: _userId,
                          recipientName: name,
                        ),
                        icon: const Icon(Icons.work_outline_rounded),
                        label: AppText(context.l10n.navHire),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('talent-save'),
                        onPressed: _userId.isEmpty ? null : _toggleSave,
                        icon: Icon(
                          _isSaved ? Icons.bookmark : Icons.bookmark_border,
                        ),
                        label: AppText(
                          _isSaved ? context.l10n.saved : context.l10n.save,
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey('talent-block'),
                        onPressed: _userId.isEmpty ? null : _toggleBlock,
                        icon: Icon(
                          _blocked ? Icons.person_add_alt_1 : Icons.block,
                        ),
                        label: AppText(
                          _blocked
                              ? context.l10n.commonUnblock
                              : context.l10n.commonBlock,
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey('talent-report'),
                        onPressed: _userId.isEmpty ? null : _report,
                        icon: const Icon(Icons.flag_outlined),
                        label: AppText(context.l10n.messagesreport),
                      ),
                      TextButton.icon(
                        key: const ValueKey('talent-review'),
                        onPressed: _userId.isEmpty ? null : _review,
                        icon: const Icon(Icons.star_border_rounded),
                        label: AppText(context.l10n.profilerate),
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
                    context.l10n.profileselectedWork,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: displayFont,
                      fontFamilyFallback: const ['Roboto', 'Arial'],
                      color: (Theme.of(context).brightness == Brightness.dark
                          ? canvas
                          : navy),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_portfolio.isEmpty)
                    AppText(context.l10n.emptyNoPortfolioWork)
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
                                if ((entry['description'] as String? ?? '')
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
