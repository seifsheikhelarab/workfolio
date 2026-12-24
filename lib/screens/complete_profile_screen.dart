import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import 'company_terms_screen.dart';
import 'individual_terms_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/profile_options.dart';
import '../widgets/profile_choice.dart';
import '../widgets/common.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({
    super.key,
    required this.fullName,
    required this.email,
    this.initialType,
    this.pickCompanyDocuments,
    this.password,
  });
  final String fullName, email;
  final String? password;
  final String? initialType;
  final Future<List<String>> Function()? pickCompanyDocuments;
  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{
    for (final name in [
      'Phone number',
      'Professional title',
      'Bio / About me',
      'Experience',
      'Legal company name',
      'Company registration number',
      'Official business email',
      'Company industry',
      'About the company',
      'Company website',
    ])
      name: TextEditingController(),
  };
  late String? _type = widget.initialType;
  final Map<String, List<String>> _companyDocuments = {
    'Commercial registration': [],
    'Tax registration / supporting legal documentation': [],
  };
  final Map<String, Uint8List> _companyDocumentBytes = {};
  bool get _hasCompanyDocuments =>
      _companyDocuments.values.every((docs) => docs.isNotEmpty);

  @override
  void initState() {
    super.initState();
    if (widget.initialType == 'Company') _restoreCompany();
  }

  Future<void> _restoreCompany() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fields['Legal company name']!.text =
          prefs.getString('company_name') ?? '';
      _fields['Company registration number']!.text =
          prefs.getString('company_registration') ?? '';
      _fields['Official business email']!.text =
          prefs.getString('profile_business_email') ?? widget.email;
      _fields['Company industry']!.text =
          prefs.getString('company_industry') ?? '';
      _fields['About the company']!.text = prefs.getString('profile_bio') ?? '';
      _fields['Company website']!.text =
          prefs.getString('company_website') ?? '';
      final savedCountry = prefs.getString('profile_phone_country');
      if (savedCountry != null && phoneCountries.contains(savedCountry)) {
        _country = savedCountry;
      }
      final savedPhone = prefs.getString('profile_phone') ?? '';
      final prefix = callingCode(_country);
      _fields['Phone number']!.text = savedPhone.startsWith(prefix)
          ? savedPhone.substring(prefix.length)
          : savedPhone;
      final location = prefs.getString('profile_location');
      if (egyptGovernorates.contains(location)) _governorate = location;
      _photo = AccountStore.instance.profilePhotoBytes;
    });
  }

  Future<void> _chooseCompanyDocuments(String category) async {
    try {
      if (widget.pickCompanyDocuments != null) {
        final files = await widget.pickCompanyDocuments!();
        if (mounted && files.isNotEmpty) {
          setState(() => _companyDocuments[category] = files);
        }
        return;
      }
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
        allowMultiple: true,
        withData: true,
      );
      final files = result?.files ?? const [];
      if (files.isEmpty) return;
      final bytes = files.first.bytes;
      if (bytes != null) _companyDocumentBytes[category] = bytes;
      if (mounted) {
        setState(
          () => _companyDocuments[category] = files
              .map((file) => file.name)
              .toList(),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(context.l10n.onboardingcouldNotOpenDocumentPicker),
          ),
        );
      }
    }
  }

  String _country = phoneCountries.first;
  String? _governorate, _university, _major;
  Set<String> _skills = {};
  final List<_ProfessionalLink> _links = [_ProfessionalLink()];

  Uint8List? _photo;
  bool _saving = false;
  String _value(String name) => _fields[name]!.text.trim();

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  final _documentsKey = GlobalKey();

  void _reveal(BuildContext target, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: AppText(message), duration: const Duration(seconds: 3)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        alignment: .25,
        duration: const Duration(milliseconds: 180),
      );
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      final first = invalid.reduce((a, b) {
        double y(FormFieldState<Object?> field) =>
            (field.context.findRenderObject() as RenderBox)
                .localToGlobal(Offset.zero)
                .dy;
        return y(a) <= y(b) ? a : b;
      });
      final fallback = context.l10n.onboardingcompleteTheHighlightedField;
      _reveal(
        first.context,
        first.errorText == context.l10n.commonRequired
            ? fallback
            : first.errorText ?? fallback,
      );
      return;
    }
    final company = _type == 'Company';
    if (company && !_hasCompanyDocuments) {
      _reveal(
        _documentsKey.currentContext!,
        context.l10n.onboardingselectBothCategoriesOf,
      );
      return;
    }
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() => _saving = true);
    try {
      final accepted = await Navigator.of(context).push<bool>(
        formRoute(
          context,
          (_) => company
              ? const CompanyTermsScreen()
              : IndividualTermsScreen(accountType: _type!),
        ),
      );
      if (accepted != true || !mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final number = nationalPhoneNumber(_country, _value('Phone number'));
      final phone = '${callingCode(_country)}$number';
      final links = [
        for (final link in _links)
          if (link.url.text.trim().isNotEmpty)
            {
              'website': link.website == 'Other website'
                  ? link.customName.text.trim()
                  : link.website!,
              'url': _normalizedUrl(link.url.text.trim()),
            },
      ];
      final profileDetails = <String, dynamic>{
        'headline': company
            ? _value('Company industry')
            : _value('Professional title'),
        'location': _governorate ?? '',
        'bio': company ? _value('About the company') : _value('Bio / About me'),
        'phone': phone,
        'phoneCountry': _country,
        if (!company) 'skills': _skills.toList(),
        if (!company) 'experience': _value('Experience'),
        if (!company) 'university': _university ?? '',
        if (!company) 'major': _major ?? '',
        if (!company) 'links': links,
      };
      final companyDetails = company
          ? <String, dynamic>{
              'businessEmail': _value('Official business email'),
              'industry': _value('Company industry'),
              'about': _value('About the company'),
              'website': _value('Company website'),
              'location': _governorate ?? '',
              'phone': phone,
              'phoneCountry': _country,
              'representativeName': widget.fullName,
            }
          : const <String, dynamic>{};
      final consentInputs = AccountStore.instance.consentsForDocumentTypes(
        company
            ? const ['company_terms']
            : const ['individual_terms', 'privacy_policy'],
      );
      await AccountStore.instance.register(
        type: _type!,
        fullName: company ? _value('Legal company name') : widget.fullName,
        categories: company ? const [] : _skills.toList(),
        hirerOptions: 'Both',
        businessName: _type == 'Company' ? _value('Legal company name') : '',
        registrationNumber: _type == 'Company'
            ? _value('Company registration number')
            : '',
        documents: company
            ? [
                for (final entry in _companyDocuments.entries)
                  for (final filename in entry.value) '${entry.key}: $filename',
              ]
            : const [],
        acceptedCompanyTerms: company,
        acceptedIndividualTerms: !company,
        email: widget.email,
        password: widget.password,
        profileDetails: profileDetails,
        companyDetails: companyDetails,
        consentInputs: consentInputs,
        companyLogoBytes: company ? _photo : null,
        companyLogoName: company ? 'company-logo.png' : null,
      );
      await prefs.setString('profile_email', widget.email);
      await prefs.setString('profile_phone', phone);
      await prefs.setString('profile_phone_country', _country);
      await prefs.setString('profile_location', _governorate!);
      if (company) {
        await prefs.setString('company_representative', widget.fullName);
        await prefs.setString('company_industry', _value('Company industry'));
        await prefs.setString('company_website', _value('Company website'));
        await prefs.setString('profile_role', _value('Company industry'));
        await prefs.setString('profile_bio', _value('About the company'));
        await prefs.setString(
          'profile_business_email',
          _value('Official business email'),
        );
        await prefs.setString('profile_skills', '');
        await prefs.setStringList('profile_skills_list', []);
        await prefs.setString('profile_education', '');
        await prefs.setString('profile_experience', '');
        await prefs.setString('profile_university', '');
        await prefs.setString('profile_major', '');
        final website = _value('Company website');
        final companyLinks = website.isNotEmpty
            ? [
                {'website': 'Company website', 'url': _normalizedUrl(website)},
              ]
            : [];
        await prefs.setString('profile_links_json', jsonEncode(companyLinks));
        await prefs.setString('profile_links', website);
        AccountStore.instance.profilePhotoBytes = _photo;
        for (final entry in _companyDocuments.entries) {
          final bytes = _companyDocumentBytes[entry.key];
          if (bytes == null || entry.value.isEmpty) continue;
          await AccountStore.instance.saveCompanyDocument(
            category: entry.key == 'Commercial registration'
                ? 'commercial_registration'
                : 'tax_supporting',
            name: entry.value.first,
            bytes: bytes,
          );
        }
        if (_companyDocumentBytes.length >= 2) {
          await AccountStore.instance.submitVerification();
        }
        if (mounted) Navigator.pop(context, true);
        return;
      }
      await prefs.setString('profile_skills', _skills.join(', '));
      await prefs.setStringList('profile_skills_list', _skills.toList());
      await prefs.setString('profile_university', _university ?? '');
      await prefs.setString('profile_major', _major ?? '');
      await prefs.setString(
        'profile_education',
        [_university, _major].whereType<String>().join(' · '),
      );
      await prefs.setString('profile_links_json', jsonEncode(links));
      await prefs.setString(
        'profile_links',
        links.map((link) => '${link['website']}: ${link['url']}').join('\n'),
      );

      const keys = {
        'Professional title': 'role',
        'Bio / About me': 'bio',
        'Experience': 'experience',
        'Official business email': 'business_email',
      };
      for (final field in keys.entries) {
        if (field.key == 'Official business email' && _type != 'Company') {
          continue;
        }
        await prefs.setString('profile_${field.value}', _value(field.key));
      }
      if (_photo != null) await AccountStore.instance.setProfilePhoto(_photo);
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    String key,
    String label, {
    bool required = false,
    int lines = 1,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: _fields[key],
      maxLines: lines,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: required
          ? (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return context.l10n.commonRequired;
              if (key == 'Official business email' &&
                  !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
                return context.l10n.onboardingenterAValidBusinessEmail;
              }
              return null;
            }
          : null,
    ),
  );

  String _normalizedUrl(String value) =>
      value.contains('://') ? value : 'https://$value';

  Widget _choice(
    String label,
    String? value,
    VoidCallback onTap, {
    bool required = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: FormField<String>(
      key: ValueKey('$label:$value'),
      initialValue: value,
      validator: (_) =>
          required && value == null ? context.l10n.commonRequired : null,
      builder: (state) => InkWell(
        key: ValueKey('choose-$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: state.errorText,
            border: const OutlineInputBorder(),
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          isEmpty: value == null,
          child: Text(
            value ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
  );

  Widget _phoneField() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: _choice('Country code', callingCode(_country), () async {
            final country = await chooseProfileOption(
              context,
              title: context.l10n.onboardingSelectCountry,
              options: phoneCountries,
              selected: _country,
              label: phoneCountryLabel,
            );
            if (mounted && country != null) setState(() => _country = country);
          }),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            controller: _fields['Phone number'],
            keyboardType: TextInputType.phone,
            inputFormatters: [
              TextInputFormatter.withFunction((old, next) {
                final normalized = next.text.replaceAllMapped(
                  RegExp('[٠-٩۰-۹]'),
                  (match) => (match[0]!.codeUnitAt(0) % 16).toString(),
                );
                return next.copyWith(text: normalized);
              }),
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(15),
            ],
            decoration: InputDecoration(
              labelText: context.l10n.onboardingPhoneNumber,
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              final digits = nationalPhoneNumber(_country, value ?? '');
              if (digits.length < 5 ||
                  digits.length + callingCode(_country).length - 1 > 15) {
                return context.l10n.onboardingenterAValidPhoneNumber;
              }
              if (_country.startsWith('Egypt|') &&
                  digits.length != 10 &&
                  digits.length != 8 &&
                  digits.length != 9) {
                return context.l10n.onboardingenterAValidEgyptianPhone;
              }
              return null;
            },
          ),
        ),
      ],
    ),
  );

  Widget _skillsField() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _choice(
          'Skills',
          _skills.isEmpty ? null : context.l10n.selectedCount(_skills.length),
          () async {
            final selected = await chooseProfileSkills(
              context,
              professionalSkills,
              _skills,
            );
            if (mounted && selected != null) setState(() => _skills = selected);
          },
        ),
        if (_skills.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final skill in _skills)
                InputChip(
                  label: Text(skill),
                  onDeleted: () => setState(() => _skills.remove(skill)),
                ),
            ],
          ),
      ],
    ),
  );

  Widget _educationFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppText(
        context.l10n.onboardingeducation,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      _choice('University', _university, () async {
        final result = await chooseProfileOption(
          context,
          title: context.l10n.onboardingEgyptianUniversities,
          options: egyptUniversities,
          selected: _university,
          allowCustom: true,
        );
        if (mounted && result != null) setState(() => _university = result);
      }),
      _choice(context.l10n.onboardingMajorFieldOfStudy, _major, () async {
        final result = await chooseProfileOption(
          context,
          title: context.l10n.onboardingSelectMajor,
          options: academicMajors,
          selected: _major,
          allowCustom: true,
        );
        if (mounted && result != null) setState(() => _major = result);
      }),
    ],
  );

  Widget _professionalLinks() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: AppText(
              context.l10n.onboardingprofessionalLinks,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(context.l10n.onboardingLinksCount(_links.length)),
          IconButton(
            tooltip: context.l10n.onboardingAddAnotherLink,
            onPressed: _links.length >= 5
                ? null
                : () => setState(() => _links.add(_ProfessionalLink())),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      for (var i = 0; i < _links.length; i++) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _choice(
                context.l10n.websiteNumber(i + 1),
                _links[i].website,
                () async {
                  final link = _links[i];
                  final selected = await chooseProfileOption(
                    context,
                    title: context.l10n.onboardingSelectWebsite,
                    options: professionalWebsites,
                    selected: link.website,
                  );
                  if (mounted && _links.contains(link) && selected != null) {
                    setState(() => link.website = selected);
                  }
                },
              ),
            ),
            if (_links.length > 1)
              IconButton(
                tooltip: context.l10n.onboardingRemoveLink,
                icon: const Icon(Icons.close),
                onPressed: () {
                  final removed = _links[i];
                  setState(() => _links.removeAt(i));
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => removed.dispose(),
                  );
                },
              ),
          ],
        ),
        if (_links[i].website == 'Other website') ...[
          TextFormField(
            key: ObjectKey(_links[i].customName),
            controller: _links[i].customName,
            decoration: InputDecoration(
              labelText: context.l10n.onboardingWebsiteName,
              border: const OutlineInputBorder(),
            ),
            validator: (value) =>
                _links[i].url.text.trim().isNotEmpty &&
                    (value ?? '').trim().isEmpty
                ? 'Enter website name'
                : null,
          ),
          const SizedBox(height: 10),
        ],
        TextFormField(
          key: ObjectKey(_links[i].url),
          controller: _links[i].url,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText:
                _links[i].website != null &&
                    _links[i].website != 'Other website'
                ? context.l10n.profileNamedUrl(_links[i].website!)
                : context.l10n.profileWebsiteUrl,
            hintText: context.l10n.sharedUrlHint,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return _links[i].website == null ? null : 'Enter URL';
            }
            if (_links[i].website == null) return 'Select a website';
            final parsed = Uri.tryParse(_normalizedUrl(value!.trim()));
            if (parsed == null ||
                !['http', 'https'].contains(parsed.scheme) ||
                !parsed.host.contains('.') ||
                parsed.host.contains(' ')) {
              return 'Enter a valid URL';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: !isPhone(context),
    appBar: AppBar(title: AppText(context.l10n.onboardingcompleteYourProfile)),
    body: Stack(
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        FormViewport(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: isPhone(context)
                  ? ScrollViewKeyboardDismissBehavior.onDrag
                  : null,
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: GlassSurface(
                  radius: 26,
                  padding: const EdgeInsets.all(26),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppText(
                          context.l10n.onboardingcompleteYourProfile,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFamily: displayFont,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          context.l10n.onboardingchooseYourAccountTypeAnd,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          initialValue: widget.fullName,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: context.l10n.fullName,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          initialValue: widget.email,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: context.l10n.authEmailAddress,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          context.l10n.onboardingemailVerificationNotVerified,
                          style: const TextStyle(color: orange),
                        ),
                        TextButton(
                          onPressed: () async {
                            try {
                              await ApiClient.instance.sendVerificationEmail(
                                email: widget.email,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: AppText(
                                      context
                                          .l10n
                                          .onboardingverificationEmailSentCheckYour,
                                    ),
                                  ),
                                );
                              }
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: AppText(
                                      context
                                          .l10n
                                          .onboardingcouldNotSendTheVerification,
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          child: AppText(
                            context.l10n.onboardingresendVerificationEmail,
                          ),
                        ),
                        const SizedBox(height: 18),
                        DropdownButtonFormField<String>(
                          initialValue: _type,
                          decoration: InputDecoration(
                            labelText: context.l10n.onboardingAccountType,
                            border: const OutlineInputBorder(),
                          ),
                          items: ['Freelancer', 'Hirer', 'Company']
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: AppText(type),
                                ),
                              )
                              .toList(),
                          validator: (value) => value == null
                              ? context.l10n.onboardingselectAnAccountType
                              : null,
                          onChanged: widget.initialType == 'Company'
                              ? null
                              : (value) => setState(() => _type = value),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundImage: _photo == null
                                  ? null
                                  : MemoryImage(_photo!),
                              child: _photo == null
                                  ? const Icon(Icons.person_outline)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final image = await ImagePicker().pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 800,
                                  );
                                  if (image == null) return;
                                  final bytes = await image.readAsBytes();
                                  if (mounted) setState(() => _photo = bytes);
                                },
                                icon: const Icon(Icons.image_outlined),
                                label: AppText(
                                  _type == 'Company'
                                      ? context.l10n.onboardingCompanyLogo
                                      : context.l10n.onboardingProfilePicture,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _phoneField(),
                        _choice('Location', _governorate, () async {
                          final selected = await chooseProfileOption(
                            context,
                            title: context.l10n.onboardingSelectGovernorate,
                            options: egyptGovernorates,
                            selected: _governorate,
                          );
                          if (mounted && selected != null) {
                            setState(() => _governorate = selected);
                          }
                        }, required: true),
                        if (_type == 'Company') ...[
                          _field(
                            'Legal company name',
                            context.l10n.onboardingLegalCompanyName,
                            required: true,
                          ),
                          _field(
                            'Company registration number',
                            context.l10n.onboardingCompanyRegistrationNumber,
                            required: true,
                          ),
                          _field(
                            'Official business email',
                            context.l10n.onboardingOfficialBusinessEmail,
                            required: true,
                            keyboard: TextInputType.emailAddress,
                          ),
                          _field(
                            'Company industry',
                            context.l10n.onboardingCompanyIndustry,
                            required: true,
                          ),
                          _field(
                            'About the company',
                            context.l10n.onboardingAboutCompany,
                            required: true,
                            lines: 3,
                          ),
                          _field(
                            'Company website',
                            context.l10n.onboardingCompanyWebsite,
                            keyboard: TextInputType.url,
                          ),
                          const SizedBox(height: 12),
                          AppText(
                            context.l10n.onboardinglegalDocumentation,
                            key: _documentsKey,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AppText(
                            context
                                .l10n
                                .onboardingbothDocumentCategoriesAreRequired,
                          ),
                          const SizedBox(height: 12),
                          for (final category in _companyDocuments.keys) ...[
                            CardBox(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    category,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _chooseCompanyDocuments(category),
                                    icon: const Icon(Icons.upload_file),
                                    label: AppText(
                                      context
                                          .l10n
                                          .onboardingselectLegalDocuments,
                                    ),
                                  ),
                                  for (final filename
                                      in _companyDocuments[category]!)
                                    ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.check_circle_outline,
                                        color: sky,
                                      ),
                                      title: Text(filename),
                                      trailing: IconButton(
                                        tooltip: context
                                            .l10n
                                            .onboardingRemoveDocument,
                                        icon: const Icon(Icons.close),
                                        onPressed: () => setState(
                                          () => _companyDocuments[category]!
                                              .remove(filename),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          AppText(
                            context
                                .l10n
                                .onboardingfrontendPreviewSelectSampleDocuments,
                            style: const TextStyle(color: orange, fontSize: 12),
                          ),
                        ] else ...[
                          _field(
                            'Professional title',
                            context.l10n.professionalTitle,
                            required: true,
                          ),
                          _field(
                            'Bio / About me',
                            context.l10n.onboardingBioAboutMe,
                            lines: 3,
                          ),
                          _skillsField(),
                          _field(
                            'Experience',
                            context.l10n.onboardingExperience,
                            lines: 3,
                          ),
                          _educationFields(),
                          _professionalLinks(),
                          if (_type != null)
                            AppText(
                              context
                                  .l10n
                                  .onboardingidentityAndSelfieVerificationAre,
                            ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed:
                              _saving ||
                                  (!isPhone(context) &&
                                      _type == 'Company' &&
                                      !_hasCompanyDocuments)
                              ? null
                              : _save,
                          child: AppText(
                            _saving
                                ? context.l10n.commonSaving
                                : context.l10n.authContinueToTerms,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          context.l10n.onboardingprofileDetailsAreStoredOn,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ProfessionalLink {
  String? website;
  final url = TextEditingController();
  final customName = TextEditingController();
  void dispose() {
    url.dispose();
    customName.dispose();
  }
}
