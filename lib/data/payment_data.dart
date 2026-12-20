import 'package:intl/intl.dart';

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

final _egpFormat = NumberFormat('#,##0.00', 'en');

String egp(int minor) => 'EGP ${_egpFormat.format(minor / 100)}';

int projectCommissionMinor(int agreedMinor) => (agreedMinor * 6 + 50) ~/ 100;
int projectNetMinor(int agreedMinor) =>
    agreedMinor - projectCommissionMinor(agreedMinor);

/// Sponsored status and expiry from a job's own server fields.
String? sponsoredLabel(Map<String, dynamic> job) {
  final until = DateTime.tryParse(job['sponsoredUntil'] as String? ?? '');
  if (job['sponsored'] == true) {
    return until == null ? 'Sponsored' : 'Sponsored until ${_shortDate(until)}';
  }
  if (until != null) return 'Sponsorship expired ${_shortDate(until)}';
  return null;
}

String _shortDate(DateTime value) =>
    DateFormat('yyyy-MM-dd').format(value.toLocal());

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
