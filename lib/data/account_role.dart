import 'business_suite.dart';
import '../widgets/common.dart';

/// One account identity for UI decisions, derived from `/me` `user.role`
/// (platform admin) and `user.accountType` (company, hirer, freelancer).
enum AccountRole { platformAdmin, company, hirer, freelancer }

AccountRole deriveAccountRole({
  required String? platformRole,
  required String accountType,
}) {
  if (platformRole == 'admin') return AccountRole.platformAdmin;
  return switch (accountType.toLowerCase()) {
    'company' => AccountRole.company,
    'hirer' => AccountRole.hirer,
    _ => AccountRole.freelancer,
  };
}

/// The single policy for role-based navigation and capabilities.
///
/// It mirrors the server's access rules: publishing needs verification, and
/// company-backed actions also need an active Business Suite Pro term.
class AccountRolePolicy {
  const AccountRolePolicy({
    required this.role,
    required this.verified,
    required this.companyTermsAccepted,
    required this.individualTermsAccepted,
    required this.privacyPolicyAccepted,
    required this.companySubscriptionActive,
    required this.companyAccessStage,
  });

  final AccountRole role;
  final bool verified;
  final bool companyTermsAccepted;
  final bool individualTermsAccepted;
  final bool privacyPolicyAccepted;
  final bool companySubscriptionActive;
  final CompanyAccessStage companyAccessStage;

  bool get isAdmin => role == AccountRole.platformAdmin;
  bool get isCompany => role == AccountRole.company;

  bool get canEnterAccount =>
      isAdmin || !isCompany || companyAccessStage == CompanyAccessStage.active;

  bool get canPublishSocialPosts =>
      isAdmin || (verified && (!isCompany || companySubscriptionActive));

  bool get canPublishOpportunities =>
      isAdmin ||
      (verified &&
          (role == AccountRole.hirer ||
              (isCompany && companySubscriptionActive)));

  bool get canApplyForOpportunities =>
      isAdmin || (verified && (!isCompany || companySubscriptionActive));

  Set<Section> get allowedSections {
    const base = {
      Section.feed,
      Section.jobs,
      Section.search,
      Section.messages,
      Section.notifications,
      Section.consultations,
      Section.settings,
      Section.profile,
      Section.workspace,
    };
    if (isAdmin) {
      return {
        ...base,
        Section.hiring,
        Section.business,
        Section.admin,
      };
    }
    final sections = {...base};
    if (role == AccountRole.company || role == AccountRole.hirer) {
      sections.add(Section.hiring);
    }
    if (role == AccountRole.company && companySubscriptionActive) {
      sections.add(Section.business);
    }
    return sections;
  }
}
