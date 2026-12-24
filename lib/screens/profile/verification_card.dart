import 'package:material_ui/material_ui.dart';

import '../../data/account_store.dart';
import '../../data/verification_document_picker.dart';
import '../../l10n/enum_labels.dart';
import '../../widgets/common.dart';

/// Account verification status, document capture and submission controls.
class VerificationCard extends StatelessWidget {
  const VerificationCard({
    super.key,
    required this.onCapturePhoto,
    required this.onSubmit,
  });

  final Future<void> Function({required bool selfie}) onCapturePhoto;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AccountStore.instance,
      builder: (context, _) {
        final account = AccountStore.instance;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_user_outlined, color: sky),
                const SizedBox(width: 9),
                Expanded(
                  child: AppText(
                    account.isVerified
                        ? 'Identity verified'
                        : 'Account verification',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(label: AppText(account.verificationStatus)),
              ],
            ),
            AppText(
              context.l10n.profileAccountType(
                localizedEnumLabel(context, account.accountType),
              ),
            ),
            if (account.accountType != 'Company') ...[
              const SizedBox(height: 9),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: account.isVerified
                        ? null
                        : () => onCapturePhoto(selfie: false),
                    icon: Icon(
                      account.identityPhotoBytes == null
                          ? Icons.badge_outlined
                          : Icons.check_circle_outline,
                    ),
                    label: AppText(
                      account.identityPhotoBytes == null
                          ? 'Take ID photo'
                          : 'Retake ID photo',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: account.isVerified
                        ? null
                        : () => onCapturePhoto(selfie: true),
                    icon: Icon(
                      account.selfiePhotoBytes == null
                          ? Icons.face_outlined
                          : Icons.check_circle_outline,
                    ),
                    label: AppText(
                      account.selfiePhotoBytes == null
                          ? 'Take selfie'
                          : 'Retake selfie',
                    ),
                  ),
                ],
              ),
              if (account.identityPhotoBytes != null &&
                  account.selfiePhotoBytes != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: account.verificationSubmitted
                      ? AppText(context.l10n.profilesubmittedForReviewPending)
                      : FilledButton.icon(
                          onPressed: onSubmit,
                          icon: const Icon(Icons.send_outlined),
                          label: AppText(context.l10n.profilesubmitForReview),
                        ),
                ),
            ],
            if (account.accountType == 'Freelancer' &&
                account.freelancerCategories.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: AppText(
                  context.l10n.profileCategories(
                    account.freelancerCategories.join(', '),
                  ),
                ),
              ),
            if (account.accountType == 'Hirer')
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: AppText(
                  context.l10n.profileHiringFor(account.hirerPreference),
                ),
              ),
            if (account.accountType == 'Company' &&
                account.companyName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(account.companyName),
              ),
            if (account.accountType == 'Company') ...[
              const SizedBox(height: 9),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final files = await pickVerificationDocumentFiles();
                      if (files.isEmpty) return;
                      final file = files.first;
                      await account.saveCompanyDocument(
                        category: 'commercial_registration',
                        name: file.name,
                        bytes: file.bytes,
                      );
                    },
                    icon: const Icon(Icons.upload_file),
                    label: AppText(context.l10n.profilecommercialRegistration),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final files = await pickVerificationDocumentFiles();
                      if (files.isEmpty) return;
                      final file = files.first;
                      await account.saveCompanyDocument(
                        category: 'tax_supporting',
                        name: file.name,
                        bytes: file.bytes,
                      );
                    },
                    icon: const Icon(Icons.upload_file),
                    label: AppText(context.l10n.profiletaxSupportingDocuments),
                  ),
                ],
              ),
              AppText(context.l10n.profilebothCategoriesAreRequiredDocuments),
              if (account.verificationRejected)
                AppText(
                  (account.verificationReviewNote ?? '').isEmpty
                      ? context.l10n.profileVerificationRejected
                      : context.l10n.profileVerificationRejectedWithNote(
                          account.verificationReviewNote!,
                        ),
                  style: const TextStyle(color: orange),
                ),
              AppText(
                context.l10n.profileLegalFilesSelected(
                  account.verificationFiles.length,
                ),
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black54,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  onPressed:
                      account.verificationFiles.length >= 2 &&
                          account.companyTermsAccepted &&
                          !account.verificationSubmitted
                      ? onSubmit
                      : null,
                  icon: const Icon(Icons.send_outlined),
                  label: AppText(context.l10n.profilesubmitCompanyVerification),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
