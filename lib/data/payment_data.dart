import 'business_suite.dart';

enum PaymentPurpose { project, subscription, sponsored }

const annualSubscriptionMinor = businessSuiteAnnualMinor;

int? parseEgpMinor(String input) {
  final clean = input.trim();
  if (!RegExp(r'^\d{1,9}(?:\.\d{1,2})?$').hasMatch(clean)) return null;
  final parts = clean.split('.');
  final minor =
      int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
  return minor > 0 ? minor : null;
}

String egp(int minor) {
  final digits = (minor ~/ 100).toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return 'EGP $grouped.${(minor % 100).toString().padLeft(2, '0')}';
}

int projectCommissionMinor(int agreedMinor) => (agreedMinor * 6 + 50) ~/ 100;
int projectNetMinor(int agreedMinor) =>
    agreedMinor - projectCommissionMinor(agreedMinor);

double get configuredEgpPerUsd {
  final rate = double.tryParse(
    const String.fromEnvironment(
      'WORKFOLIO_EGP_PER_USD',
      defaultValue: '54.054',
    ),
  );
  return rate != null && rate.isFinite && rate > 0 ? rate : 54.054;
}

int? get sponsoredPriceMinor => parseEgpMinor(
  const String.fromEnvironment('WORKFOLIO_SPONSORED_PRICE_EGP'),
);

class PaymentQuote {
  const PaymentQuote({
    required this.purpose,
    required this.title,
    required this.recipient,
    required this.amountMinor,
  });
  final PaymentPurpose purpose;
  final String title, recipient;
  final int? amountMinor;
  int? get commissionMinor =>
      purpose == PaymentPurpose.project && amountMinor != null
      ? projectCommissionMinor(amountMinor!)
      : null;
  int? get netMinor => purpose == PaymentPurpose.project && amountMinor != null
      ? projectNetMinor(amountMinor!)
      : null;
}
