import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/profile_content_store.dart';
import '../data/web_file_picker.dart';
import '../widgets/common.dart';
import 'profile/edit_profile_dialog.dart';
import 'profile/profile_activity.dart';
import 'profile/profile_header.dart';
import 'profile/profile_portfolio.dart';
import 'profile/subscription_card.dart';
import 'profile/verification_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  final _createPostController = TextEditingController();
  final _portfolioTitleController = TextEditingController();
  final _portfolioDescriptionController = TextEditingController();

  String name = '';
  String role = '';
  String location = '';
  String bio = '';
  Map<String, String> professionalDetails = {};
  List<String> savedSkills = const [];
  bool _mediaPhotos = true;

  List<Map<String, String>> projects = [];

  @override
  void initState() {
    super.initState();
    _refreshAccount();
    _loadPortfolio();
  }

  Future<void> _refreshAccount() async {
    try {
      await AccountStore.instance.refreshFromServer();
    } catch (_) {
      // Offline: fall back to the cached values.
    }
    final prefs = await _prefs;
    await _loadProfile(prefs);
  }

  Future<void> _loadPortfolio() async {
    try {
      final data = await ApiClient.instance.myPortfolio();
      final items = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        projects = [
          for (final item in items)
            {
              'title': item['title'] as String? ?? 'Untitled',
              'category': 'Portfolio',
              'description': item['description'] as String? ?? '',
              'tools': '',
            },
        ];
      });
    } catch (_) {
      // Offline: the portfolio section stays empty until the next load.
    }
  }

  @override
  void dispose() {
    _createPostController.dispose();
    _portfolioTitleController.dispose();
    _portfolioDescriptionController.dispose();
    super.dispose();
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'WF';

    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  Future<void> _loadProfile(SharedPreferences prefs) async {
    if (!mounted) return;

    setState(() {
      name = prefs.getString('profile_name') ?? name;
      role = prefs.getString('profile_role') ?? role;
      location = prefs.getString('profile_location') ?? location;
      bio = prefs.getString('profile_bio') ?? bio;
      final storedSkills = prefs.get('profile_skills');
      savedSkills =
          prefs.getStringList('profile_skills_list') ??
          (storedSkills is List
              ? storedSkills.whereType<String>().toList()
              : (storedSkills as String? ?? '')
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList());
      professionalDetails = {
        for (final key in ['experience', 'education', 'links'])
          key: prefs.getString('profile_$key') ?? '',
      };
    });
  }

  Future<void> _captureVerificationPhoto({required bool selfie}) async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1400,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (selfie) {
        await AccountStore.instance.saveSelfiePhoto(bytes);
      } else {
        await AccountStore.instance.saveIdentityPhoto(bytes);
      }
      if (mounted) {
        _showMessage(context.l10n.profilePhotoPreviewOnly);
      }
    } catch (_) {
      if (mounted) {
        _showMessage(context.l10n.onboardingAllowCamera);
      }
    }
  }

  Future<void> _submitVerification() async {
    try {
      await AccountStore.instance.submitVerification();
      if (mounted) {
        _showMessage(context.l10n.profileVerificationSubmittedPending);
      }
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage(context.l10n.noticeCouldNotSubmitVerification);
    }
  }

  Future<void> _createProfilePost() async {
    if (!AccountStore.instance.canPublishSocialPosts) {
      _showMessage(AccountStore.instance.postRestrictionMessage);
      return;
    }
    _createPostController.clear();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.feedcreateAPost),
        content: SizedBox(
          width: 440,
          child: TextField(
            controller: _createPostController,
            autofocus: true,
            maxLines: 5,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: context.l10n.profileWhatWouldYouLikeToShare,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final value = _createPostController.text.trim();
              if (value.isNotEmpty) Navigator.pop(dialogContext, value);
            },
            child: AppText(context.l10n.post),
          ),
        ],
      ),
    );
    _createPostController.clear();
    if (text == null || text.trim().isEmpty) return;
    try {
      await ApiClient.instance.createPost(body: text.trim());
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
      return;
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
      return;
    }
    await ProfileContentStore.instance.addPost(text.trim());
    if (mounted) _showMessage(context.l10n.feedPostPublished);
  }

  Future<void> _uploadPortfolioItem() async {
    _portfolioTitleController.clear();
    _portfolioDescriptionController.clear();
    Uint8List? imageBytes;
    Uint8List? fileBytes;
    String? fileName;
    bool photos = true;
    String? attachmentError;
    final item = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          final fieldFill = dark
              ? const Color(0xff243b57)
              : const Color(0xffedf5fb);
          return AlertDialog(
            title: AppText(
              context.l10n.profileuploadPortfolioWork,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                fontFamily: displayFont,
              ),
            ),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _portfolioTitleController,
                      decoration: InputDecoration(
                        labelText: context.l10n.companyProjectTitle,
                        filled: true,
                        fillColor: fieldFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _portfolioDescriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: context.l10n.searchdescription,
                        filled: true,
                        fillColor: fieldFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          label: AppText(context.l10n.profilephotos),
                          icon: const Icon(Icons.image_outlined),
                        ),
                        ButtonSegment(
                          value: false,
                          label: AppText(context.l10n.profilefiles),
                          icon: const Icon(Icons.attach_file),
                        ),
                      ],
                      selected: {photos},
                      onSelectionChanged: (value) => refreshDialog(() {
                        photos = value.first;
                        imageBytes = null;
                        fileBytes = null;
                        fileName = null;
                        attachmentError = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    if (imageBytes != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          imageBytes!,
                          height: 130,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    if (fileName != null)
                      ListTile(
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Text(
                          fileName!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          context.l10n.profileFileSizeKb(
                            ((fileBytes?.length ?? 0) / 1024).toStringAsFixed(
                              0,
                            ),
                          ),
                        ),
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            final webFiles = await pickWebFiles(
                              imagesOnly: photos,
                            );
                            if (webFiles != null) {
                              if (webFiles.isEmpty) return;
                              final file = webFiles.first;
                              if (file.bytes.length > 2 * 1024 * 1024) {
                                refreshDialog(
                                  () => attachmentError =
                                      context.l10n.profilePhotoTooLarge,
                                );
                                return;
                              }
                              refreshDialog(() {
                                if (photos) {
                                  imageBytes = file.bytes;
                                  fileBytes = null;
                                  fileName = null;
                                } else {
                                  fileBytes = file.bytes;
                                  fileName = file.name;
                                  imageBytes = null;
                                }
                                attachmentError = null;
                              });
                              return;
                            }
                            if (photos) {
                              final image = await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 80,
                                maxWidth: 1400,
                              );
                              if (image == null) return;
                              final data = await image.readAsBytes();
                              if (!dialogContext.mounted) return;
                              refreshDialog(() {
                                if (data.length > 2 * 1024 * 1024) {
                                  attachmentError =
                                      context.l10n.profilePhotoTooLarge;
                                  return;
                                }
                                imageBytes = data;
                                attachmentError = null;
                              });
                            } else {
                              final result = await FilePicker.platform
                                  .pickFiles(
                                    withData: true,
                                    type: FileType.any,
                                  );
                              if (result == null || !dialogContext.mounted) {
                                return;
                              }
                              final file = result.files.single;
                              refreshDialog(() {
                                if (file.size > 2 * 1024 * 1024 ||
                                    file.bytes == null ||
                                    file.bytes!.isEmpty) {
                                  attachmentError =
                                      context.l10n.profileChooseFileUnder2Mb;
                                  return;
                                }
                                fileBytes = file.bytes;
                                fileName = file.name;
                                attachmentError = null;
                              });
                            }
                          } catch (_) {
                            if (dialogContext.mounted) {
                              refreshDialog(
                                () => attachmentError =
                                    context.l10n.noticeCouldNotOpenMediaPicker,
                              );
                            }
                          }
                        },
                        icon: Icon(
                          photos ? Icons.image_outlined : Icons.upload_file,
                        ),
                        label: AppText(
                          photos
                              ? (imageBytes == null
                                    ? 'Choose photo'
                                    : 'Change photo')
                              : (fileName == null
                                    ? 'Choose file'
                                    : 'Change file'),
                        ),
                      ),
                    ),
                    AppText(context.l10n.profilephotosOrFilesUpTo),
                    if (attachmentError != null)
                      Text(
                        attachmentError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: AppText(context.l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () {
                  if (_portfolioTitleController.text.trim().isEmpty ||
                      (photos ? imageBytes == null : fileBytes == null)) {
                    refreshDialog(
                      () => attachmentError =
                          context.l10n.profileEnterProjectTitleAttachment,
                    );
                    return;
                  }
                  {
                    Navigator.pop(dialogContext, {
                      'title': _portfolioTitleController.text.trim(),
                      'description': _portfolioDescriptionController.text
                          .trim(),
                      'image': imageBytes,
                      'fileName': fileName,
                      'fileBytes': fileBytes,
                    });
                  }
                },
                child: AppText(context.l10n.profileaddToPortfolio),
              ),
            ],
          );
        },
      ),
    );
    _portfolioTitleController.clear();
    _portfolioDescriptionController.clear();
    if (item == null) return;
    imageBytes = item['image'] as Uint8List?;
    try {
      String? imageKey;
      if (imageBytes != null) {
        imageKey = await ApiClient.instance.uploadBytes(
          area: 'portfolio',
          contentType: contentTypeForImage(imageBytes!),
          bytes: imageBytes!,
        );
      }
      await ApiClient.instance.addPortfolio(
        title: item['title']! as String,
        description: item['description']! as String,
        imageKey: imageKey,
      );
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
      return;
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
      return;
    }
    await ProfileContentStore.instance.addPortfolio(
      title: item['title']! as String,
      description: item['description']! as String,
      imageBytes: imageBytes,
      fileName: item['fileName'] as String?,
      fileBytes: item['fileBytes'] as Uint8List?,
    );
    await _loadPortfolio();
    if (mounted) {
      setState(() => _mediaPhotos = item['fileBytes'] == null);
      _showMessage(context.l10n.profilePortfolioAdded);
    }
  }

  Future<void> _downloadPortfolioFile(ProfileContentEntry entry) async {
    if (entry.fileBytes == null || entry.fileName == null) return;
    try {
      await FilePicker.platform.saveFile(
        fileName: entry.fileName,
        bytes: entry.fileBytes,
      );
    } catch (_) {
      if (mounted) _showMessage(context.l10n.noticeCouldNotSaveFile);
    }
  }

  Future<void> _editProfile() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => EditProfileDialog(
        name: name,
        role: role,
        location: location,
        bio: bio,
      ),
    );

    if (result == null) return;
    try {
      await ApiClient.instance.updateUser(name: result['name']!);
      await ApiClient.instance.updateProfile({
        'headline': result['role']!,
        'location': result['location']!,
        'bio': result['bio']!,
      });
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
      return;
    } catch (_) {
      if (mounted) {
        _showMessage(context.l10n.noticeSavedLocally);
      }
    }
    final prefs = await _prefs;
    await prefs.setString('profile_name', result['name']!);
    await prefs.setString('profile_role', result['role']!);
    await prefs.setString('profile_location', result['location']!);
    await prefs.setString('profile_bio', result['bio']!);

    if (!mounted) return;
    setState(() {
      name = result['name']!;
      role = result['role']!;
      location = result['location']!;
      bio = result['bio']!;
    });
    _showMessage(context.l10n.profileUpdated);
  }

  Future<void> _shareProfile() async {
    final l10n = context.l10n;
    final headline = location.isEmpty ? role : l10n.metaPair(role, location);
    final profileText =
        '''
$name
$headline

$bio

${l10n.profileSharePortfolioHeader}
${projects.map((p) => l10n.profileShareProjectLine('${p['title']}')).join('\n')}

${l10n.profileShareFooter}
''';

    await Clipboard.setData(ClipboardData(text: profileText));

    if (!mounted) return;
    _showMessage(context.l10n.profileDetailsCopied);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: navy,
        ),
      );
  }

  void _showSkill(String skill) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(skill),
        content: AppText(
          'This skill is part of $name\'s professional profile.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: AppText(context.l10n.profileclose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: _prefs,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(child: AppText(context.l10n.errorLoadProfile));
        }

        return _buildProfile(
          showAvailability:
              snapshot.data!.getBool('settings_show_availability') ?? true,
        );
      },
    );
  }

  Widget _buildProfile({required bool showAvailability}) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeaderCard(
            initials: initials,
            name: name,
            role: role,
            location: location,
            bio: bio,
            onEditProfile: _editProfile,
            onShareProfile: _shareProfile,
            onCreatePost: _createProfilePost,
            onUploadPortfolio: _uploadPortfolioItem,
            onSkillTap: _showSkill,
            showAvailability: showAvailability,
          ),
          const SizedBox(height: 18),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VerificationCard(
                  onCapturePhoto: _captureVerificationPhoto,
                  onSubmit: _submitVerification,
                ),
                const CompanySubscriptionCard(),
              ],
            ),
          ),
          if (professionalDetails.values.any((value) => value.isNotEmpty)) ...[
            const SizedBox(height: 18),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    context.l10n.profileprofessionalInformation,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  for (final entry in professionalDetails.entries.where(
                    (entry) => entry.value.isNotEmpty,
                  )) ...[
                    const SizedBox(height: 12),
                    AppText(switch (entry.key) {
                      'experience' => context.l10n.profileExperience,
                      'education' => context.l10n.profileEducation,
                      'links' => context.l10n.profileLinks,
                      _ => entry.key,
                    }, style: const TextStyle(fontWeight: FontWeight.bold)),
                    AppText(entry.value),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: ProfileContentStore.instance,
            builder: (context, _) {
              final pinned = ProfileContentStore.instance.pinnedEntries;
              if (pinned.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.push_pin_rounded,
                            color: orange,
                            size: 19,
                          ),
                          const SizedBox(width: 7),
                          AppText(
                            context.l10n.profilepinned,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final entry in pinned) ...[
                        ProfileActivityCard(
                          entry: entry,
                          authorName: name,
                          onDownloadFile: _downloadPortfolioFile,
                        ),
                        if (entry != pinned.last) const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          ProfilePortfolioSection(
            projects: projects,
            mediaPhotos: _mediaPhotos,
            onMediaPhotosChanged: (photos) =>
                setState(() => _mediaPhotos = photos),
            onUpload: _uploadPortfolioItem,
            onDownloadFile: _downloadPortfolioFile,
          ),
          AnimatedBuilder(
            animation: ProfileContentStore.instance,
            builder: (context, _) {
              final activity = ProfileContentStore.instance.activityEntries
                  .where((entry) => !entry.pinned)
                  .toList();
              if (activity.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      context.l10n.profilepostsAndReposts,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final entry in activity) ...[
                      ProfileActivityCard(
                        entry: entry,
                        authorName: name,
                        onDownloadFile: _downloadPortfolioFile,
                      ),
                      if (entry != activity.last) const SizedBox(height: 12),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
