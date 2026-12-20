import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../widgets/localized_text.dart';

enum PaymentPurpose { project, subscription, sponsored }

int? parseEgpMinor(String input) {
  final clean = input.trim();
  if (!RegExp(r'^\d{1,9}(?:\.\d{1,2})?$').hasMatch(clean)) return null;
  final parts = clean.split('.');
  final minor =
      int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
  return minor > 0 ? minor : null;
}

String egp(int minor) =>
    'EGP '
    '${NumberFormat('#,##0.00', Intl.getCurrentLocale()).format(minor / 100)}';

int projectCommissionMinor(int agreedMinor) => (agreedMinor * 6 + 50) ~/ 100;
int projectNetMinor(int agreedMinor) =>
    agreedMinor - projectCommissionMinor(agreedMinor);

/// Sponsored status and expiry from a job's own server fields.
String? sponsoredLabel(BuildContext context, Map<String, dynamic> job) {
  final until = DateTime.tryParse(job['sponsoredUntil'] as String? ?? '');
  final date = until == null
      ? null
      : DateFormat.yMMMd(
          Localizations.localeOf(context).toString(),
        ).format(until.toLocal());
  if (job['sponsored'] == true) {
    return date == null
        ? context.l10n.jobsSponsored
        : context.l10n.jobsSponsoredUntil(date);
  }
  if (date != null) return context.l10n.jobsSponsorshipExpired(date);
  return null;
}

/// What a checkout is for. The server prices every checkout; the client only
/// names the target (workspace, organization or job) and displays the result.
class PaymentQuote {
  const PaymentQuote({
    required this.purpose,
    required this.title,
    required this.recipient,
    this.amountMinor,
    this.workspaceId,
    this.organizationId,
    this.jobId,
  });

  final PaymentPurpose purpose;
  final String title, recipient;
  final int? amountMinor;
  final String? workspaceId, organizationId, jobId;

  int? get commissionMinor =>
      purpose == PaymentPurpose.project && amountMinor != null
      ? projectCommissionMinor(amountMinor!)
      : null;

  int? get netMinor => purpose == PaymentPurpose.project && amountMinor != null
      ? projectNetMinor(amountMinor!)
      : null;
}
