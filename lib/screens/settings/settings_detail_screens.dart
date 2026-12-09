import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/common.dart';

class _DetailPage extends StatelessWidget {
  const _DetailPage({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      title: AppText(title),
      backgroundColor: Colors.transparent,
      foregroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.white
          : navy,
      elevation: 0,
    ),
    body: Stack(
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ],
    ),
  );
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
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _name.text = p.getString('profile_name') ?? 'Hanna N.';
    _role.text = p.getString('profile_role') ?? 'Product designer';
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
  Widget build(BuildContext context) => _DetailPage(
    title: widget.arabic ? 'المعلومات الشخصية' : 'Personal information',
    child: CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(widget.arabic ? 'الاسم' : 'Full name', _name),
          _field(
            widget.arabic ? 'المسمى الوظيفي' : 'Professional title',
            _role,
          ),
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
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: AppText(
                      widget.arabic
                          ? 'تم حفظ البيانات على هذا الجهاز'
                          : 'Profile details saved on this device',
                    ),
                  ),
                );
              }
            },
            child: AppText(widget.arabic ? 'حفظ التغييرات' : 'Save changes'),
          ),
        ],
      ),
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
  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _DetailPage(
    title: widget.arabic ? 'كلمة المرور والأمان' : 'Password and security',
    child: CardBox(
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
          _pass(
            widget.arabic ? 'كلمة المرور الحالية' : 'Current password',
            _old,
          ),
          _pass(widget.arabic ? 'كلمة المرور الجديدة' : 'New password', _new),
          _pass(
            widget.arabic
                ? 'تأكيد كلمة المرور الجديدة'
                : 'Confirm new password',
            _confirm,
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: navy),
            onPressed: () {
              final msg = _new.text.length < 8
                  ? (widget.arabic
                        ? 'كلمة المرور يجب أن تكون 8 أحرف على الأقل'
                        : 'Password must be at least 8 characters')
                  : _new.text != _confirm.text
                  ? (widget.arabic
                        ? 'كلمتا المرور غير متطابقتين'
                        : 'Passwords do not match')
                  : (widget.arabic
                        ? 'الواجهة جاهزة، لكن تغيير كلمة المرور الفعلي يحتاج ربط خدمة المصادقة'
                        : 'The form is validated, but changing the real password requires an authentication backend');
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: AppText(msg)));
            },
            child: AppText(
              widget.arabic ? 'تحديث كلمة المرور' : 'Update password',
            ),
          ),
          const Divider(height: 32),
          ListTile(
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
  Widget build(BuildContext context) => _DetailPage(
    title: arabic ? 'مركز المساعدة' : 'Help center',
    child: CardBox(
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
    ),
  );
}

Widget _faq(BuildContext c, String q, String a) => ExpansionTile(
  title: AppText(q),
  children: [
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Align(alignment: Alignment.centerLeft, child: AppText(a)),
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
  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _DetailPage(
    title: widget.arabic ? 'إرسال ملاحظات' : 'Send feedback',
    child: CardBox(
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: ['Suggestion', 'Bug report', 'Other']
                .map((v) => DropdownMenuItem(value: v, child: AppText(v)))
                .toList(),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: navy),
            onPressed: () {
              if (_subject.text.trim().isEmpty || _body.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: AppText(
                      widget.arabic
                          ? 'اكتبي العنوان والتفاصيل أولاً'
                          : 'Please enter a subject and message',
                    ),
                  ),
                );
                return;
              }
              final messenger = ScaffoldMessenger.of(context);
              SharedPreferences.getInstance().then((prefs) async {
                final previous =
                    prefs.getStringList('workfolio_feedback') ?? <String>[];
                previous.add(
                  '${DateTime.now().toIso8601String()}|$_type|${_subject.text.trim()}|${_body.text.trim()}',
                );
                await prefs.setStringList('workfolio_feedback', previous);
                messenger.showSnackBar(
                  SnackBar(
                    content: AppText(
                      widget.arabic
                          ? 'تم حفظ ملاحظتك على هذا الجهاز. إرسالها للفريق يحتاج ربط Backend.'
                          : 'Feedback saved on this device. Sending it to the team requires a backend connection.',
                    ),
                  ),
                );
                _subject.clear();
                _body.clear();
              });
            },
            child: AppText(widget.arabic ? 'إرسال' : 'Submit feedback'),
          ),
        ],
      ),
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  Widget build(BuildContext context) => _DetailPage(
    title: arabic ? 'عن Workfolio' : 'About Workfolio',
    child: CardBox(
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
            title: AppText(arabic ? 'الإصدار' : 'Version'),
            trailing: const AppText('1.0.0'),
          ),
          ListTile(
            title: AppText(arabic ? 'المنصة' : 'Platform'),
            trailing: const AppText('Flutter'),
          ),
        ],
      ),
    ),
  );
}

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key, required this.arabic});
  final bool arabic;
  @override
  Widget build(BuildContext context) => _DetailPage(
    title: arabic ? 'حذف الحساب' : 'Delete account',
    child: CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 48),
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
                ? 'هذه الخطوة لا يمكن التراجع عنها. واجهة التأكيد جاهزة، لكن حذف بيانات الحساب فعلياً لا يمكن تنفيذه قبل ربط التطبيق بخادم الحسابات.'
                : 'This action cannot be undone. The confirmation UI is ready, but actual account and data deletion cannot happen until an account backend is connected.',
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: AppText(arabic ? 'رجوع' : 'Go back'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (c) => AlertDialog(
                title: AppText(
                  arabic ? 'تأكيد طلب الحذف' : 'Confirm deletion request',
                ),
                content: AppText(
                  arabic
                      ? 'لن يتم حذف الحساب الآن لأن خدمة الحسابات غير متصلة.'
                      : 'The account will not be deleted now because no account service is connected.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c),
                    child: const AppText('OK'),
                  ),
                ],
              ),
            ),
            child: AppText(arabic ? 'متابعة' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
