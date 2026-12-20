import 'package:flutter/material.dart';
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
      'Edit profile',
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
                      label: const AppText('Upload profile photo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              _field(_name, 'Full name'),
              _field(_role, 'Job title'),
              _field(_location, 'Location'),
              _field(_bio, 'About you', maxLines: 4, required: false),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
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
        child: const AppText('Save changes'),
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
        labelText: appString(context, label),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return appString(context, 'Please enter $label');
        }
        return null;
      },
    ),
  );
}
