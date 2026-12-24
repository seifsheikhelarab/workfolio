import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/feed_store.dart';
import '../widgets/feed_cards.dart';
import '../widgets/common.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({
    super.key,
    required this.onHire,
    required this.onJobs,
    required this.onSkillTap,
    this.foldableOpen = false,
    this.canPost = true,
  });

  final ValueChanged<String> onHire;
  final VoidCallback onJobs;
  final ValueChanged<String> onSkillTap;
  final bool foldableOpen;
  final bool canPost;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  bool followingOnly = false;
  final _feedSearch = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    FeedStore.instance.realtimeRevision.addListener(_onRealtimeRevision);
    _loadFeed();
  }

  void _onRealtimeRevision() {
    if (mounted) _loadFeed();
  }

  @override
  void dispose() {
    FeedStore.instance.realtimeRevision.removeListener(_onRealtimeRevision);
    _debounce?.cancel();
    _feedSearch.dispose();
    super.dispose();
  }

  void _loadFeed({bool refresh = true}) {
    FeedStore.instance.load(
      refresh: refresh,
      filter: followingOnly ? 'following' : null,
      q: _feedSearch.text.trim().isEmpty ? null : _feedSearch.text.trim(),
    );
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _loadFeed);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: navy,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  bool get _canPost =>
      widget.canPost && AccountStore.instance.canPublishSocialPosts;

  Future<void> createPost() async {
    if (!_canPost) {
      showMessage(AccountStore.instance.postRestrictionMessage);
      return;
    }
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const _CreatePostDialog(),
    );

    if (result != null && mounted) {
      try {
        await ApiClient.instance.createPost(body: result);
      } on ApiException catch (error) {
        if (mounted) showMessage(error.message);
        return;
      } catch (_) {
        if (mounted) showMessage('Could not reach the server.');
        return;
      }
      await FeedStore.instance.load(refresh: true);
      if (mounted) showMessage(context.l10n.feedPostPublished);
    }
  }

  void showImageMessage() {
    showMessage(
      _canPost
          ? context.l10n.profileImageUploadNotConnected
          : AccountStore.instance.postRestrictionMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AccountStore.instance,
      builder: (context, _) => SliverPageFrame(
        slivers: [
          SliverToBoxAdapter(child: _header(context)),
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final narrow =
                  constraints.crossAxisExtent < 900 &&
                  !(widget.foldableOpen && constraints.crossAxisExtent >= 600);

              final feedSlivers = <Widget>[
                SliverToBoxAdapter(
                  child: Composer(
                    onCreatePost: createPost,
                    onImageTap: showImageMessage,
                    canPost: _canPost,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                _feedList(),
              ];

              final sidebar = Column(
                children: [
                  WelcomeCard(onJobs: widget.onJobs),
                  const SizedBox(height: 16),
                  TalentCard(onHire: widget.onHire),
                  const SizedBox(height: 16),
                  TrendingCard(onSkillTap: widget.onSkillTap),
                ],
              );

              if (narrow) {
                return SliverMainAxisGroup(
                  slivers: [
                    ...feedSlivers,
                    if (!followingOnly) SliverToBoxAdapter(child: sidebar),
                  ],
                );
              }

              return SliverCrossAxisGroup(
                slivers: [
                  SliverCrossAxisExpanded(
                    flex: 1,
                    sliver: SliverMainAxisGroup(slivers: feedSlivers),
                  ),
                  if (!followingOnly)
                    SliverConstrainedCrossAxis(
                      maxExtent: 315,
                      sliver: SliverPadding(
                        padding: const EdgeInsets.only(left: 20),
                        sliver: SliverToBoxAdapter(
                          child: SizedBox(width: 295, child: sidebar),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        _todayLabel(context),
        style: TextStyle(
          color: (Theme.of(context).brightness == Brightness.dark
              ? orange
              : Colors.black45),
          fontSize: 13,
        ),
      ),
      const SizedBox(height: 7),
      AppText(
        _greeting(context),
        style: TextStyle(
          fontSize: 29,
          fontWeight: FontWeight.w800,
          fontFamily: displayFont,
          fontFamilyFallback: const ['Roboto', 'Arial'],
          color: (Theme.of(context).brightness == Brightness.dark
              ? canvas
              : navy),
        ),
      ),
      const SizedBox(height: 22),
      TextField(
        controller: _feedSearch,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          labelText: context.l10n.feedSearchTheFeed,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
      const SizedBox(height: 16),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: AppText(context.l10n.feedexplore)),
          ButtonSegment(value: true, label: AppText(context.l10n.following)),
        ],
        selected: {followingOnly},
        onSelectionChanged: (values) {
          setState(() => followingOnly = values.first);
          _loadFeed();
        },
      ),
      const SizedBox(height: 16),
    ],
  );

  Widget _feedList() => AnimatedBuilder(
    animation: FeedStore.instance,
    builder: (context, _) {
      final store = FeedStore.instance;
      final posts = store.posts;
      if (store.loading && posts.isEmpty) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }
      if (store.error != null && posts.isEmpty) {
        return SliverToBoxAdapter(
          child: CardBox(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(child: AppText(store.error!)),
            ),
          ),
        );
      }
      return SliverMainAxisGroup(
        slivers: [
          if (followingOnly && posts.isEmpty)
            SliverToBoxAdapter(
              child: CardBox(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: AppText(context.l10n.emptyNoFollowedPosts),
                ),
              ),
            ),
          SliverList.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: post.kind == 'project'
                    ? ServerProjectPost(
                        post: post,
                        onHire: widget.onHire,
                        onMessage: showMessage,
                      )
                    : ServerPostCard(post: post, onMessage: showMessage),
              );
            },
          ),
          if (store.nextCursor != null)
            SliverToBoxAdapter(
              child: TextButton(
                onPressed: () => _loadFeed(refresh: false),
                child: AppText(context.l10n.feedloadMore),
              ),
            ),
        ],
      );
    },
  );
}

class _CreatePostDialog extends StatefulWidget {
  const _CreatePostDialog();

  @override
  State<_CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<_CreatePostDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    child: GlassSurface(
      radius: 20,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                context.l10n.feedcreateAPost,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? canvas
                      : navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 180,
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textAlignVertical: TextAlignVertical.top,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hintText: context.l10n.profileWhatWouldYouLikeToShare,
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xff182536).withValues(alpha: .52)
                        : Colors.white.withValues(alpha: .78),
                    contentPadding: const EdgeInsets.all(15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white24
                            : const Color(0xffcbd9e5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white24
                            : const Color(0xffcbd9e5),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: AppText(context.l10n.commonCancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: navy),
                    onPressed: () {
                      final text = _controller.text.trim();
                      if (text.isNotEmpty) Navigator.pop(context, text);
                    },
                    child: AppText(context.l10n.post),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// COMPOSER

class Composer extends StatelessWidget {
  const Composer({
    super.key,
    required this.onCreatePost,
    required this.onImageTap,
    this.canPost = true,
  });

  final VoidCallback onCreatePost;
  final VoidCallback onImageTap;
  final bool canPost;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Row(
        children: [
          Avatar(initials: _initialsFor(AccountStore.instance.name), size: 42),
          const SizedBox(width: 13),
          Expanded(
            child: InkWell(
              onTap: onCreatePost,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 43,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xff182536).withValues(alpha: .62)
                      : const Color(0xfff1f6fa),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: AppText(
                  canPost
                      ? context.l10n.feedShareUpdatePlaceholder
                      : 'Verify your identity to post',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? orange
                        : Colors.black45),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: context.l10n.feedAddImage,
            onPressed: onImageTap,
            icon: Icon(
              canPost ? Icons.image_outlined : Icons.lock_outline,
              color: sky,
            ),
          ),
        ],
      ),
    );
  }
}

// WELCOME CARD

class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.onJobs});

  final VoidCallback onJobs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.feedcreateAPost,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : Colors.white),
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontSize: 20,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            context.l10n.feedmeetYourCommunityFindYour,
            style: const TextStyle(
              color: Color(0xffcfdaee),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onJobs,
              style: FilledButton.styleFrom(backgroundColor: orange),
              child: AppText(context.l10n.feedexploreJobs),
            ),
          ),
        ],
      ),
    );
  }
}

// TALENT CARD

class TalentCard extends StatefulWidget {
  const TalentCard({super.key, required this.onHire});

  final ValueChanged<String> onHire;

  @override
  State<TalentCard> createState() => _TalentCardState();
}

class _TalentCardState extends State<TalentCard> {
  List<(String, String, String, String)> _people = const [];
  List<(String, String, String, String)> _all = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ApiClient.instance.freelancers();
      final people = <(String, String, String, String)>[];
      for (final item in items) {
        final person = item['user'] as Map<String, dynamic>? ?? const {};
        final profile = item['profile'] as Map<String, dynamic>? ?? const {};
        final name = person['name'] as String? ?? 'Freelancer';
        final initials = name
            .trim()
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
        people.add((
          person['id'] as String? ?? '',
          initials.isEmpty ? 'WF' : initials,
          name,
          profile['headline'] as String? ?? 'Creative',
        ));
      }
      if (mounted) {
        setState(() {
          _all = people;
          _people = people.take(3).toList();
        });
      }
    } catch (_) {
      // The directory is optional on the feed; leave the card empty.
    }
  }

  Future<void> _showAllTalent() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.feedseeAllTalent),
        content: SizedBox(
          width: 420,
          height: 420,
          child: ListView.builder(
            itemCount: _all.length,
            itemBuilder: (context, index) {
              final person = _all[index];
              return ListTile(
                leading: Avatar(initials: person.$2, size: 36),
                title: AppText(person.$3),
                subtitle: AppText(person.$4),
                onTap: () => Navigator.pop(dialogContext, person.$1),
              );
            },
          ),
        ),
      ),
    );
    if (selected != null) widget.onHire(selected);
  }

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.feedpeopleToKnow,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          if (_people.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppText(
                context.l10n.feednoFreelancersLoadedYet,
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black45),
                  fontSize: 12,
                ),
              ),
            )
          else
            for (final p in _people)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => widget.onHire(p.$1),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Avatar(initials: p.$2, size: 38),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                p.$3,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: displayFont,
                                  fontSize: 12,
                                ),
                              ),
                              AppText(
                                p.$4,
                                style: TextStyle(
                                  color:
                                      (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? orange
                                      : Colors.black45),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          size: 17,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? sky
                              : navy),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          TextButton(
            onPressed: _all.isEmpty ? null : _showAllTalent,
            child: AppText(context.l10n.feedseeAllTalent),
          ),
        ],
      ),
    );
  }
}

// TRENDING CARD

class TrendingCard extends StatefulWidget {
  const TrendingCard({super.key, required this.onSkillTap});

  final ValueChanged<String> onSkillTap;

  @override
  State<TrendingCard> createState() => _TrendingCardState();
}

class _TrendingCardState extends State<TrendingCard> {
  List<String> _skills = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ApiClient.instance.trendingSkills();
      final skills = [
        for (final item in items)
          if ((item['skill'] as String? ?? '').trim().isNotEmpty)
            item['skill'] as String,
      ];
      if (mounted) setState(() => _skills = skills.take(6).toList());
    } catch (_) {
      // Leave the card empty when the trending endpoint is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.feedtrendingSkills,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 13),
          if (_skills.isEmpty)
            AppText(
              context.l10n.feednoSkillsYet,
              style: TextStyle(
                color: (Theme.of(context).brightness == Brightness.dark
                    ? orange
                    : Colors.black45),
                fontSize: 12,
              ),
            )
          else
            Wrap(
              spacing: 7,
              runSpacing: 8,
              children: _skills.map((skill) {
                return ActionChip(
                  label: AppText(skill),
                  onPressed: () => widget.onSkillTap(skill),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

String _todayLabel(BuildContext context) {
  return DateFormat.yMMMMEEEEd(
    Localizations.localeOf(context).toString(),
  ).format(DateTime.now());
}

String _greeting(BuildContext context) {
  final hour = DateTime.now().hour;
  final l10n = context.l10n;
  final greeting = hour < 12
      ? l10n.greetingMorning
      : hour < 17
      ? l10n.greetingAfternoon
      : l10n.greetingEvening;
  final parts = AccountStore.instance.name.trim().split(RegExp(r'\s+'));
  final first = parts.isEmpty ? '' : parts.first;
  return first.isEmpty ? greeting : l10n.greetingWithName(greeting, first);
}

String _initialsFor(String name) {
  final initials = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
  return initials.isEmpty ? 'WF' : initials;
}
