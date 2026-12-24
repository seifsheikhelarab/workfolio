import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/account_store.dart';
import '../../data/api_client.dart';
import '../../widgets/common.dart';

/// Edits the profile name, headline, location, bio and photo.
class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    super.key,
    required this.name,
    required this.role,
    required this.location,
    required this.bio,
  });

  final String name;
  final String role;
  final String location;
  final String bio;

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  late final _role = TextEditingController(text: widget.role);
  late final _location = TextEditingController(text: widget.location);
  late final _bio = TextEditingController(text: widget.bio);

  Future<void> _pickProfilePhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 82,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    try {
      await AccountStore.instance.setProfilePhoto(bytes);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.message)));
      }
      return;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _location.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(
      context.l10n.profileeditProfile,
      style: TextStyle(
        fontFamily: displayFont,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).brightness == Brightness.dark ? canvas : navy,
      ),
    ),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Avatar(
                    initials: _name.text.isEmpty
                        ? 'U'
                        : _name.text.trim()[0].toUpperCase(),
                    size: 52,
                    image: AccountStore.instance.profilePhotoBytes == null
                        ? null
                        : MemoryImage(AccountStore.instance.profilePhotoBytes!),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickProfilePhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: AppText(context.l10n.profileuploadProfilePhoto),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              _field(_name, context.l10n.fullName),
              _field(_role, context.l10n.profileJobTitle),
              _field(_location, context.l10n.location),
              _field(_bio, context.l10n.aboutYou, maxLines: 4, required: false),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: AppText(context.l10n.commonCancel),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Theme.of(context).brightness == Brightness.dark
              ? canvas
              : Colors.white,
        ),
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, {
            'name': _name.text.trim(),
            'role': _role.text.trim(),
            'location': _location.text.trim(),
            'bio': _bio.text.trim(),
          });
        },
        child: AppText(context.l10n.saveChanges),
      ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return context.l10n.pleaseEnterLabel(label);
        }
        return null;
      },
    ),
  );
}
