import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/account_store.dart';
import '../../data/api_client.dart';
import '../../widgets/common.dart';

/// A single opaque, content-sized surface for every Settings dialog.
class SettingsPopup extends StatelessWidget {
  const SettingsPopup({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final padding = MediaQuery.sizeOf(context).width < 480 ? 18.0 : 24.0;
    return Dialog(
      key: const ValueKey('settings-popup'),
      alignment: Alignment.center,
      backgroundColor: dark ? const Color(0xff1b2a3e) : const Color(0xfff5f9fd),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: dark ? const Color(0xff42546d) : const Color(0xffd5e2ee),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      constraints: const BoxConstraints(maxWidth: 720),
      child: SizedBox(
        width: 720,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(padding, 12, padding - 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      title,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: dark ? canvas : navy,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('settings-popup-close'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                key: const ValueKey('settings-popup-content'),
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    child,
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: actions,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsNotice extends StatelessWidget {
  const _SettingsNotice(this.message);
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Semantics(liveRegion: true, child: AppText(message!)),
    );
  }
}

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _name = TextEditingController(),
      _role = TextEditingController(),
      _location = TextEditingController(),
      _bio = TextEditingController();
  String? _notice;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _name.text = p.getString('profile_name') ?? '';
    _role.text = p.getString('profile_role') ?? '';
    _location.text = p.getString('profile_location') ?? '';
    _bio.text = p.getString('profile_bio') ?? '';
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
  Widget build(BuildContext context) => SettingsPopup(
    title: widget.arabic ? 'المعلومات الشخصية' : 'Personal information',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(widget.arabic ? 'الاسم' : 'Full name', _name),
        _field(widget.arabic ? 'المسمى الوظيفي' : 'Professional title', _role),
        _field(widget.arabic ? 'الموقع' : 'Location', _location),
        _field(widget.arabic ? 'نبذة عنك' : 'About you', _bio, max: 4),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: navy),
          onPressed: () async {
            final p = await SharedPreferences.getInstance();
            await p.setString('profile_name', _name.text.trim());
            await p.setString('profile_role', _role.text.trim());
            await p.setString('profile_location', _location.text.trim());
            await p.setString('profile_bio', _bio.text.trim());
            if (mounted) {
              setState(
                () => _notice = widget.arabic
                    ? 'تم حفظ البيانات على هذا الجهاز'
                    : 'Profile details saved on this device',
              );
            }
          },
          child: AppText(widget.arabic ? 'حفظ التغييرات' : 'Save changes'),
        ),
        _SettingsNotice(_notice),
      ],
    ),
  );
  Widget _field(String label, TextEditingController c, {int max = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          maxLines: max,
          decoration: InputDecoration(
            labelText: appString(context, label),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
}

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _old = TextEditingController(),
      _new = TextEditingController(),
      _confirm = TextEditingController();
  bool _obscure = true;
  String? _notice;
  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsPopup(
    title: widget.arabic ? 'كلمة المرور والأمان' : 'Password and security',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          widget.arabic ? 'تغيير كلمة المرور' : 'Change password',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : navy),
          ),
        ),
        const SizedBox(height: 16),
        _pass(widget.arabic ? 'كلمة المرور الحالية' : 'Current password', _old),
        _pass(widget.arabic ? 'كلمة المرور الجديدة' : 'New password', _new),
        _pass(
          widget.arabic ? 'تأكيد كلمة المرور الجديدة' : 'Confirm new password',
          _confirm,
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: navy),
          onPressed: () async {
            final msg = _new.text.length < 8
                ? (widget.arabic
                      ? 'كلمة المرور يجب أن تكون 8 أحرف على الأقل'
                      : 'Password must be at least 8 characters')
                : _new.text != _confirm.text
                ? (widget.arabic
                      ? 'كلمتا المرور غير متطابقتين'
                      : 'Passwords do not match')
                : _old.text.isEmpty
                ? (widget.arabic
                      ? 'أدخلي كلمة المرور الحالية'
                      : 'Enter your current password')
                : null;
            if (msg != null) {
              setState(() => _notice = msg);
              return;
            }
            try {
              await ApiClient.instance.changePassword(
                currentPassword: _old.text,
                newPassword: _new.text,
              );
              _old.clear();
              _new.clear();
              _confirm.clear();
              if (mounted) {
                setState(
                  () => _notice = widget.arabic
                      ? 'تم تحديث كلمة المرور.'
                      : 'Password updated.',
                );
              }
            } on ApiException catch (error) {
              if (mounted) setState(() => _notice = error.message);
            } catch (_) {
              if (mounted) {
                setState(
                  () => _notice = widget.arabic
                      ? 'تعذر الوصول إلى الخادم.'
                      : 'Could not reach the server.',
                );
              }
            }
          },
          child: AppText(
            widget.arabic ? 'تحديث كلمة المرور' : 'Update password',
          ),
        ),
        _SettingsNotice(_notice),
        const Divider(height: 32),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.verified_user_outlined,
            color: (Theme.of(context).brightness == Brightness.dark
                ? sky
                : navy),
          ),
          title: AppText(
            widget.arabic ? 'حالة أمان الحساب' : 'Account security status',
          ),
          subtitle: AppText(
            widget.arabic
                ? 'إعدادات الأمان المحلية متاحة. لم يتم ربط مزود تسجيل الدخول بعد.'
                : 'Local security settings are available. No sign-in provider is connected yet.',
          ),
        ),
      ],
    ),
  );
  Widget _pass(String label, TextEditingController c) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      obscureText: _obscure,
      decoration: InputDecoration(
        labelText: appString(context, label),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        suffixIcon: IconButton(
          tooltip: _obscure ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
        ),
      ),
    ),
  );
}

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  Widget build(BuildContext context) => SettingsPopup(
    title: arabic ? 'مركز المساعدة' : 'Help center',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          arabic ? 'أسئلة شائعة' : 'Frequently asked questions',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : navy),
          ),
        ),
        const SizedBox(height: 12),
        _faq(
          context,
          arabic ? 'كيف أعدّل ملفي الشخصي؟' : 'How do I edit my profile?',
          arabic
              ? 'افتحي Settings ثم Account ثم Personal information، وعدّلي البيانات واضغطي حفظ.'
              : 'Open Settings → Account → Personal information, edit your details, then tap Save.',
        ),
        _faq(
          context,
          arabic ? 'كيف أغيّر حجم الخط؟' : 'How do I change font size?',
          arabic
              ? 'من Preferences اختاري Font size وحددي الحجم المناسب.'
              : 'Open Preferences → Font size and choose your preferred size.',
        ),
        _faq(
          context,
          arabic
              ? 'هل يمكنني إيقاف الإشعارات؟'
              : 'Can I turn off notifications?',
          arabic
              ? 'يمكنك التحكم في إشعارات الهاتف والبريد من قسم Notifications.'
              : 'Use the switches in Notifications to control push and email updates.',
        ),
        _faq(
          context,
          arabic ? 'هل حذف الحساب متاح؟' : 'Can I delete my account?',
          arabic
              ? 'تأكيد الحذف موجود، لكن الحذف النهائي يحتاج ربط Backend.'
              : 'The confirmation flow is present, but permanent deletion requires a backend connection.',
        ),
      ],
    ),
  );
}

Widget _faq(BuildContext c, String q, String a) => ExpansionTile(
  title: AppText(q),
  tilePadding: EdgeInsets.zero,
  childrenPadding: const EdgeInsets.only(bottom: 14),
  expandedAlignment: AlignmentDirectional.centerStart,
  children: [
    Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppText(a),
      ),
    ),
  ],
);

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _subject = TextEditingController(), _body = TextEditingController();
  String _type = 'Suggestion';
  String? _notice;
  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsPopup(
    title: widget.arabic ? 'إرسال ملاحظات' : 'Send feedback',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          widget.arabic
              ? 'ساعدينا في تحسين Workfolio'
              : 'Help us improve Workfolio',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : navy),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: InputDecoration(
            labelText: appString(
              context,
              widget.arabic ? 'نوع الملاحظة' : 'Feedback type',
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: [
            'Suggestion',
            'Bug report',
            'Other',
          ].map((v) => DropdownMenuItem(value: v, child: AppText(v))).toList(),
          onChanged: (v) => setState(() => _type = v ?? _type),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _subject,
          decoration: InputDecoration(
            labelText: appString(
              context,
              widget.arabic ? 'العنوان' : 'Subject',
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _body,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: appString(
              context,
              widget.arabic ? 'اكتبي ملاحظاتك' : 'Your feedback',
            ),
            alignLabelWithHint: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: navy),
          onPressed: () async {
            if (_subject.text.trim().isEmpty || _body.text.trim().isEmpty) {
              setState(
                () => _notice = widget.arabic
                    ? 'Please enter a subject and message'
                    : 'Please enter a subject and message',
              );
              return;
            }
            final type = switch (_type) {
              'Bug report' => 'bug',
              'Other' => 'other',
              _ => 'suggestion',
            };
            try {
              await ApiClient.instance.sendFeedback(
                type: type,
                subject: _subject.text.trim(),
                body: _body.text.trim(),
              );
              if (!mounted) return;
              setState(
                () => _notice = widget.arabic
                    ? 'تم إرسال الملاحظات. شكراً لك.'
                    : 'Feedback sent. Thank you!',
              );
              _subject.clear();
              _body.clear();
            } catch (_) {
              final prefs = await SharedPreferences.getInstance();
              final previous =
                  prefs.getStringList('workfolio_feedback') ?? <String>[];
              previous.add(
                '${DateTime.now().toIso8601String()}|$_type|${_subject.text.trim()}|${_body.text.trim()}',
              );
              await prefs.setStringList('workfolio_feedback', previous);
              if (!mounted) return;
              setState(
                () => _notice = widget.arabic
                    ? 'تعذر الإرسال. تم حفظ الملاحظات على هذا الجهاز.'
                    : 'Could not send. Feedback saved on this device.',
              );
            }
          },
          child: AppText(widget.arabic ? 'Submit feedback' : 'Submit feedback'),
        ),
        _SettingsNotice(_notice),
      ],
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  Widget build(BuildContext context) => SettingsPopup(
    title: arabic ? 'عن Workfolio' : 'About Workfolio',
    child: Column(
      children: [
        const BrandMark(size: 100),
        const SizedBox(height: 12),
        AppText(
          'Workfolio',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : navy),
          ),
        ),
        const SizedBox(height: 6),
        AppText(
          arabic
              ? 'منصة تساعد المستقلين على عرض أعمالهم والتواصل مع فرص العمل.'
              : 'A platform that helps freelancers showcase their work and connect with opportunities.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: AppText(arabic ? 'الإصدار' : 'Version'),
          trailing: const AppText('1.0.0'),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: AppText(arabic ? 'المنصة' : 'Platform'),
          trailing: const AppText('Flutter'),
        ),
      ],
    ),
  );
}

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  bool _confirming = false;
  bool _deleting = false;
  String? _notice;
  bool get arabic => widget.arabic;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _notice = null;
    });
    try {
      await ApiClient.instance.deleteAccount(
        password: _password.text.isEmpty ? null : _password.text,
      );
      await AccountStore.instance.clearLocalData();
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) setState(() => _notice = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _notice = arabic
              ? 'تعذر الوصول إلى الخادم.'
              : 'Could not reach the server.',
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) => SettingsPopup(
    title: _confirming
        ? (arabic ? 'تأكيد طلب الحذف' : 'Confirm deletion request')
        : (arabic ? 'حذف الحساب' : 'Delete account'),
    child: _confirming
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                arabic
                    ? 'هذه الخطوة لا يمكن التراجع عنها. سيتم حذف بيانات حسابك نهائياً.'
                    : 'This cannot be undone. Your account data will be permanently deleted.',
              ),
              if (ApiClient.instance.isAuthenticated) ...[
                if (AccountStore.instance.hasPassword) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: arabic
                          ? 'كلمة المرور للتأكيد'
                          : 'Password to confirm',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: _deleting ? null : _delete,
                  child: AppText(
                    _deleting
                        ? (arabic ? 'جارٍ الحذف…' : 'Deleting…')
                        : (arabic ? 'حذف حسابي' : 'Delete my account'),
                  ),
                ),
                if (_notice != null) _SettingsNotice(_notice),
              ] else ...[
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const AppText('OK'),
                ),
              ],
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              AppText(
                arabic ? 'حذف الحساب نهائي' : 'Permanent account deletion',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 12),
              AppText(
                arabic
                    ? 'هذه الخطوة لا يمكن التراجع عنها. سيتم حذف حسابك وبياناتك نهائياً بعد إعادة التحقق.'
                    : 'This action cannot be undone. Your account and data are permanently deleted after re-authentication.',
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: AppText(arabic ? 'رجوع' : 'Go back'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => setState(() => _confirming = true),
                child: AppText(arabic ? 'متابعة' : 'Continue'),
              ),
            ],
          ),
  );
}
