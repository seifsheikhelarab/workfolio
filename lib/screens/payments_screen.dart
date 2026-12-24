import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/business_suite.dart';
import '../data/checkout_launcher.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';

part 'payments/checkout_dialog.dart';
part 'payments/payment_center.dart';
part 'payments/summary_card.dart';
part 'payments/subscription_cards.dart';
part 'payments/payout_cards.dart';
part 'payments/transactions_card.dart';
part 'payments/payout_dialogs.dart';

Future<void> openPaymentCheckout(
  BuildContext context,
  PaymentQuote quote, {
  CheckoutLauncher? launcher,
}) => showDialog<void>(
  context: context,
  builder: (_) => PaymentCheckoutDialog(quote: quote, launcher: launcher),
);

PaymentQuote companyQuote({String? organizationId, int? amountMinor}) =>
    PaymentQuote(
      purpose: PaymentPurpose.subscription,
      title: businessSuiteName,
      recipient: 'Workfolio',
      amountMinor: amountMinor ?? businessSuiteAnnualMinor,
      organizationId: organizationId,
    );

PaymentQuote sponsoredQuote(BuildContext context, {String? jobId}) =>
    PaymentQuote(
      purpose: PaymentPurpose.sponsored,
      title: context.l10n.paymentsSponsoredJobAdvertisement,
      recipient: 'Workfolio',
      jobId: jobId,
    );

PaymentQuote projectQuote({
  required String workspaceId,
  required String title,
  required String recipient,
  int? amountMinor,
}) => PaymentQuote(
  purpose: PaymentPurpose.project,
  title: title,
  recipient: recipient,
  amountMinor: amountMinor,
  workspaceId: workspaceId,
);

/// Starts the sponsored-ad checkout for [job] and opens the provider URL.
/// Returns the checkout response when the server accepted the request.
Future<Map<String, dynamic>?> startJobSponsorship(
  BuildContext context,
  Map<String, dynamic> job, {
  CheckoutLauncher? launcher,
}) async {
  final id = job['id'] as String? ?? '';
  if (id.isEmpty) return null;
  try {
    final checkout = await ApiClient.instance.sponsorJob(id);
    final url = checkout['checkoutUrl'] as String? ?? '';
    final opened = url.isNotEmpty && (launcher ?? openExternalUrl)(url);
    if (!context.mounted) return checkout;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(
            opened
                ? context.l10n.paymentsCheckoutBrowser
                : 'Open this checkout link to finish payment: $url',
          ),
        ),
      );
    return checkout;
  } on ApiException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: AppText(error.message)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: AppText(context.l10n.serverUnreachable)),
        );
    }
  }
  return null;
}

/// Lets a hirer pick one of their open jobs and buy a sponsorship for it.
Future<void> showSponsorJobPicker(
  BuildContext context, {
  CheckoutLauncher? launcher,
}) => showDialog<void>(
  context: context,
  builder: (_) => _SponsorJobDialog(launcher: launcher),
);
