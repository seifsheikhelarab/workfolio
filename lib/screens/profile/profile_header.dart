import 'package:material_ui/material_ui.dart';

import '../../data/account_store.dart';
import '../../l10n/enum_labels.dart';
import '../../widgets/common.dart';
import '../payments_screen.dart';

/// The profile summary card: cover, avatar, identity, skills and actions.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.initials,
    required this.name,
    required this.role,
    required this.location,
    required this.bio,
    required this.onEditProfile,
    required this.onShareProfile,
    required this.onCreatePost,
    required this.onUploadPortfolio,
    required this.onSkillTap,
    required this.showAvailability,
  });

  final String initials;
  final String name;
  final String role;
  final String location;
  final String bio;
  final VoidCallback onEditProfile;
  final VoidCallback onShareProfile;
  final VoidCallback onCreatePost;
  final VoidCallback onUploadPortfolio;
  final ValueChanged<String> onSkillTap;
  final bool showAvailability;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              gradient: LinearGradient(colors: [navy, sky]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: AccountStore.instance,
                  builder: (context, _) => Transform.translate(
                    offset: const Offset(0, -30),
                    child: Avatar(
                      initials: initials,
                      size: 78,
                      color: const Color(0xffdcebf5),
                      image: AccountStore.instance.profilePhotoBytes == null
                          ? null
                          : MemoryImage(
                              AccountStore.instance.profilePhotoBytes!,
                            ),
                    ),
                  ),
                ),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                  ),
                ),
                AppText(
                  location.isEmpty
                      ? localizedEnumLabel(context, role)
                      : context.l10n.metaPair(
                          localizedEnumLabel(context, role),
                          location,
                        ),
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : ink),
                  ),
                ),
                if (showAvailability) ...[
                  const SizedBox(height: 10),
                  Chip(
                    avatar: const Icon(
                      Icons.circle,
                      color: Color(0xff16803d),
                      size: 10,
                    ),
                    label: AppText(context.l10n.profileAvailableForWork),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  bio,
                  style: TextStyle(
                    height: 1.5,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : ink),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AccountStore.instance.skills.map((skill) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => onSkillTap(skill),
                      child: Tag(skill),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onEditProfile,
                      icon: const Icon(Icons.edit_outlined),
                      label: AppText(context.l10n.profileeditProfile),
                    ),
                    TextButton.icon(
                      onPressed: onShareProfile,
                      icon: const Icon(Icons.share_outlined),
                      label: AppText(context.l10n.share),
                    ),
                    ListenableBuilder(
                      listenable: AccountStore.instance,
                      builder: (context, _) {
                        final canPost =
                            AccountStore.instance.canPublishSocialPosts;
                        return FilledButton.tonalIcon(
                          onPressed: onCreatePost,
                          icon: Icon(
                            canPost
                                ? Icons.add_comment_outlined
                                : Icons.lock_outline,
                          ),
                          label: AppText(context.l10n.profilecreatePost),
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PaymentCenterScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.payments_outlined),
                      label: AppText(context.l10n.paymentspayments),
                    ),
                    OutlinedButton.icon(
                      onPressed: onUploadPortfolio,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: AppText(context.l10n.profileuploadPortfolioMedia),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
