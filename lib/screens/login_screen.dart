import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/verification_document_picker.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onAuthenticated,
    this.isDark = false,
  });

  final VoidCallback onAuthenticated;
  final bool isDark;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  static bool _googleInitialized = false;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _companyName = TextEditingController();
  final _companyRegistration = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _creatingAccount = false;
  bool _submitting = false;
  bool _hidePassword = true;
  bool _rememberMe = true;
  bool _passwordRejected = false;
  String _accountType = 'Freelancer';
  String _hirerOptions = 'Freelance projects';
  final Set<String> _freelancerCategories = {};
  final List<String> _verificationFiles = [];
  String? _signupError;
  late final AnimationController _shapeMotion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 10200),
  )..forward();
  late final AnimationController _danceMotion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_refreshFaces);
    _passwordFocus.addListener(_refreshFaces);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _companyName.dispose();
    _companyRegistration.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _shapeMotion.dispose();
    _danceMotion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _stopDance(),
        child: Stack(
          children: [
            Positioned.fill(child: AmbientBackground(isDark: widget.isDark)),
            Positioned(
              top: -100,
              right: compact ? -120 : 90,
              child: _shape(
                230,
                sky.withValues(alpha: widget.isDark ? .10 : .16),
              ),
            ),
            Positioned(
              bottom: -140,
              left: compact ? -90 : 120,
              child: _shape(
                290,
                orange.withValues(alpha: widget.isDark ? .045 : .10),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 20 : 42,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: compact
                        ? _mobileLayout()
                        : Row(
                            children: [
                              Expanded(child: _welcomePanel()),
                              const SizedBox(width: 56),
                              SizedBox(width: 440, child: _formCard()),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mobileLayout() => Column(
    children: [
      Row(
        children: [
          const BrandMark(size: 40),
          const SizedBox(width: 10),
          _brandName(),
        ],
      ),
      const SizedBox(height: 10),
      _portfolioArtwork(compact: true),
      const SizedBox(height: 12),
      _formCard(),
      const SizedBox(height: 20),
      const AppText(
        'A better place to build your next chapter.',
        style: TextStyle(color: ink),
      ),
    ],
  );

  Widget _welcomePanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const BrandMark(size: 46),
          const SizedBox(width: 12),
          _brandName(),
        ],
      ),
      const SizedBox(height: 58),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .7),
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 16, color: orange),
            SizedBox(width: 7),
            AppText(
              'A community for creative work',
              style: TextStyle(color: navy, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      const AppText(
        'Everyone starts\nsomewhere.',
        style: TextStyle(
          fontSize: 52,
          height: 1.08,
          letterSpacing: -1.8,
          fontWeight: FontWeight.w800,
          color: navy,
          fontFamily: displayFont,
          fontFamilyFallback: ['Roboto', 'Arial'],
        ),
      ),
      const SizedBox(height: 18),
      const SizedBox(
        width: 480,
        child: AppText(
          'Meet talented people, find meaningful opportunities, and show the world what you do best.',
          style: TextStyle(fontSize: 17, height: 1.6, color: ink),
        ),
      ),
      const SizedBox(height: 40),
      _portfolioArtwork(),
    ],
  );

  Widget _portfolioArtwork({bool compact = false}) {
    final artwork = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: 14, top: 24, child: _animatedCharacter(0)),
        Positioned(left: 166, top: 68, child: _animatedCharacter(1)),
        Positioned(left: 312, top: 125, child: _animatedCharacter(2)),
        Positioned(left: 365, top: 10, child: _animatedCharacter(3)),
      ],
    );
    if (!compact) return SizedBox(height: 280, child: artwork);
    return SizedBox(
      height: 194,
      child: Transform.scale(
        scale: .68,
        alignment: Alignment.topLeft,
        child: SizedBox(width: 520, height: 280, child: artwork),
      ),
    );
  }

  Widget _animatedCharacter(int index) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _startDance,
    child: AnimatedBuilder(
      animation: Listenable.merge([_shapeMotion, _danceMotion]),
      builder: (context, _) {
        final time = _shapeMotion.value * 10.2;
        final dance = _danceMotion.value;
        final danceBeat =
            math.sin(dance * math.pi * 4 + index * .65) *
            math.sin(dance * math.pi);
        const times = <double>[0, .68, 2.85, 3.45, 4.35, 5.1, 7.8, 10.2];
        const starts = <Offset>[
          Offset(-160, 80),
          Offset(-100, 120),
          Offset(180, 90),
          Offset(130, 50),
        ];
        const turns = <List<double>>[
          [-16, 0, 5, -3, 2, 0],
          [12, 0, -5, 4, -2, 0],
          [-18, 0, 7, -5, 3, 0],
          [15, 0, -7, 5, -3, 0],
        ];
        final x = _keyframe(
          time,
          const [0, .68, 2.85, 3.45, 4.35, 5.1, 7.8, 10.2],
          [
            starts[index].dx,
            0,
            0,
            index.isEven ? 7 : -7,
            index.isEven ? -4 : 4,
            0,
            index.isEven ? 2 : -2,
            0,
          ],
        );
        final y = _keyframe(time, times, [
          starts[index].dy,
          0,
          0,
          -4,
          2,
          0,
          0,
          0,
        ]);
        final angle = _keyframe(time, const [
          0,
          .68,
          2.85,
          3.45,
          4.35,
          5.1,
        ], turns[index]);
        final blink = _blinkScale(time, index);
        final passwordRevealed = !_hidePassword;
        final sad = _passwordRejected;
        final lookAtForm =
            _emailFocus.hasFocus ||
            _passwordFocus.hasFocus ||
            _email.text.isNotEmpty;
        final happy = _creatingAccount;
        final size = const [
          Size(112, 196),
          Size(104, 174),
          Size(142, 142),
          Size(96, 178),
        ][index];
        final fill = const [
          Color(0xff927ad3),
          navy,
          orange,
          Color(0xfff5bc46),
        ][index];
        final radius = const [42.0, 38.0, 71.0, 48.0][index];
        final eyeColor = index == 0 || index == 2 ? Colors.white : sky;
        final reactionTurn = sad
            ? 7.0
            : passwordRevealed
            ? -8.0
            : (lookAtForm ? 5.0 : 0.0) + (happy ? -3.0 : 0.0);
        final gaze = passwordRevealed
            ? -1.0
            : sad
            ? 0.0
            : (lookAtForm ? 1.0 : 0.0);
        return Transform.translate(
          offset: Offset(x, y + danceBeat * 7),
          child: AnimatedRotation(
            turns: reactionTurn / 360,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            child: Transform.rotate(
              angle: (angle + danceBeat * 13) * math.pi / 180,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                width: size.width,
                height: size.height,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(radius),
                  border: index == 0
                      ? Border.all(color: navy, width: 1.5)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 46),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _characterEye(eyeColor, blink, gaze, sad),
                        const SizedBox(width: 12),
                        _characterEye(eyeColor, blink, gaze, sad),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      opacity: happy || passwordRevealed || sad ? 1 : 0,
                      child: CustomPaint(
                        size: const Size(28, 12),
                        painter: sad
                            ? _SadPainter(eyeColor)
                            : passwordRevealed
                            ? _SneakyPainter(eyeColor)
                            : _SmilePainter(eyeColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _characterEye(Color color, double blink, double gaze, bool sad) =>
      Transform.scale(
        scaleY: blink,
        child: Container(
          width: 13,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment(gaze * .45, sad ? .65 : 0),
          child: Container(
            width: 5,
            height: 7,
            decoration: BoxDecoration(
              color: color == Colors.white || color == sky ? navy : sky,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );

  void _refreshFaces() {
    if (mounted) setState(() {});
  }

  double _keyframe(double t, List<double> times, List<double> values) {
    for (var i = 1; i < times.length; i++) {
      if (t <= times[i]) {
        final progress = ((t - times[i - 1]) / (times[i] - times[i - 1])).clamp(
          0.0,
          1.0,
        );
        final eased = Curves.easeInOut.transform(progress);
        return values[i - 1] + (values[i] - values[i - 1]) * eased;
      }
    }
    return values.last;
  }

  double _blinkScale(double t, int index) {
    final phase = index % 3 * .14;
    for (final start in [1.0 + phase, 2.9 + (index % 2) * .18]) {
      if (t >= start && t <= start + .14) {
        return 1 - Curves.easeInOut.transform((t - start) / .14) * .92;
      }
      if (t > start + .14 && t <= start + .28) {
        return .08 + Curves.easeOut.transform((t - start - .14) / .14) * .92;
      }
    }
    return 1;
  }

  Widget _brandName() => const AppText(
    'workfolio',
    style: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      letterSpacing: -.8,
      color: navy,
      fontFamily: displayFont,
      fontFamilyFallback: ['Roboto', 'Arial'],
    ),
  );

  Widget _formCard() => GlassSurface(
    radius: 26,
    padding: const EdgeInsets.fromLTRB(34, 34, 34, 28),
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            _creatingAccount ? 'Create your account' : 'Welcome back',
            style: const TextStyle(
              fontSize: 26,
              color: navy,
              fontWeight: FontWeight.w800,
              fontFamily: displayFont,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            _creatingAccount
                ? 'Start building your Workfolio profile.'
                : 'Sign in to continue to your Workfolio.',
            style: const TextStyle(color: Colors.black54, height: 1.4),
          ),
          const SizedBox(height: 26),
          if (_creatingAccount) ...[
            _label('Full name'),
            const SizedBox(height: 7),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: _input(
                context,
                'Your name',
                Icons.person_outline_rounded,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? appString(context, 'Enter your name')
                  : null,
            ),
            const SizedBox(height: 16),
            _label('Account type'),
            const SizedBox(height: 7),
            DropdownButtonFormField<String>(
              initialValue: _accountType,
              decoration: _input(
                context,
                'Choose account type',
                Icons.work_outline,
              ),
              items: const ['Hirer', 'Freelancer', 'Company']
                  .map(
                    (type) =>
                        DropdownMenuItem(value: type, child: AppText(type)),
                  )
                  .toList(),
              onChanged: (type) {
                if (type != null) {
                  setState(() {
                    _accountType = type;
                    _signupError = null;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            if (_accountType == 'Freelancer') ...[
              _label('Freelance categories · choose up to 6'),
              const SizedBox(height: 7),
              Wrap(
                spacing: 7,
                runSpacing: 2,
                children:
                    [
                      'Designer',
                      'Marketer',
                      'Developer',
                      'Writer',
                      'Photographer',
                      'Illustrator',
                      'Video editor',
                      'Animator',
                      'Product manager',
                      'UX researcher',
                    ].map((category) {
                      final selected = _freelancerCategories.contains(category);
                      return FilterChip(
                        label: AppText(category),
                        selected: selected,
                        onSelected: (value) {
                          setState(() {
                            if (value && _freelancerCategories.length < 6) {
                              _freelancerCategories.add(category);
                            } else if (!value) {
                              _freelancerCategories.remove(category);
                            } else {
                              _signupError =
                                  'You can choose up to 6 categories.';
                            }
                          });
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: 14),
            ],
            if (_accountType == 'Hirer') ...[
              _label('What are you hiring for?'),
              const SizedBox(height: 7),
              DropdownButtonFormField<String>(
                initialValue: _hirerOptions,
                decoration: _input(
                  context,
                  'Select hiring need',
                  Icons.groups_outlined,
                ),
                items: const ['Freelance projects', 'Full-time roles', 'Both']
                    .map(
                      (option) => DropdownMenuItem(
                        value: option,
                        child: AppText(option),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _hirerOptions = value);
                },
              ),
              const SizedBox(height: 14),
            ],
            if (_accountType == 'Company') ...[
              _label('Legal company name'),
              const SizedBox(height: 7),
              TextFormField(
                controller: _companyName,
                decoration: _input(
                  context,
                  'Registered company name',
                  Icons.business,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? appString(context, 'Enter your company name')
                    : null,
              ),
              const SizedBox(height: 14),
              _label('Company registration number'),
              const SizedBox(height: 7),
              TextFormField(
                controller: _companyRegistration,
                decoration: _input(
                  context,
                  'Registration number',
                  Icons.badge_outlined,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? appString(context, 'Enter company registration number')
                    : null,
              ),
              const SizedBox(height: 14),
            ],
            if (_accountType == 'Company')
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickIdentityDocuments,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: const AppText('Upload legal documents'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _captureCompanyDocument,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const AppText('Scan with camera'),
                  ),
                ],
              ),
            if (_verificationFiles.isNotEmpty) ...[
              const SizedBox(height: 4),
              for (final file in _verificationFiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file, size: 15, color: sky),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          file,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            AppText(
              'Documents stay on this device in this demo; secure review is not connected yet.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.black.withValues(alpha: .58),
              ),
            ),
            if (_signupError != null) ...[
              const SizedBox(height: 4),
              AppText(
                _signupError!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
            const SizedBox(height: 14),
          ],
          _label('Email address'),
          const SizedBox(height: 7),
          TextFormField(
            controller: _email,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            decoration: _input(
              context,
              'you@example.com',
              Icons.mail_outline_rounded,
            ),
            validator: (v) =>
                (v == null || !v.contains('@') || !v.contains('.'))
                ? appString(context, 'Enter a valid email address')
                : null,
          ),
          const SizedBox(height: 16),
          _label('Password'),
          const SizedBox(height: 7),
          TextFormField(
            controller: _password,
            focusNode: _passwordFocus,
            obscureText: _hidePassword,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_passwordRejected) {
                setState(() => _passwordRejected = false);
              }
            },
            onFieldSubmitted: (_) => _submit(),
            decoration:
                _input(
                  context,
                  'At least 8 characters',
                  Icons.lock_outline_rounded,
                ).copyWith(
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: sky,
                    ),
                  ),
                ),
            validator: (v) => (v == null || v.length < 8)
                ? appString(context, 'Use at least 8 characters')
                : null,
          ),
          const SizedBox(height: 9),
          if (!_creatingAccount)
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _rememberMe,
                    activeColor: navy,
                    onChanged: (v) => setState(() => _rememberMe = v ?? false),
                  ),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: AppText(
                    'Remember me',
                    style: TextStyle(fontSize: 12, color: ink),
                  ),
                ),
                TextButton(
                  onPressed: () => _message(
                    'Password recovery needs an authentication service.',
                  ),
                  child: const AppText(
                    'Forgot password?',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 17),
          SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              onPressed: _submitting ? null : _submit,
              child: AppText(
                _submitting
                    ? 'Please wait'
                    : _creatingAccount
                    ? 'Create account'
                    : 'Sign in',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 19),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade300)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: AppText(
                  'or continue with',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey.shade300)),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _submitting ? null : _googleSignIn,
            icon: const Icon(Icons.g_mobiledata_rounded, size: 25, color: navy),
            label: const AppText(
              'Google',
              style: TextStyle(color: navy, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xffe4e9f1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppText(
                _creatingAccount
                    ? 'Already have an account? '
                    : 'New to Workfolio? ',
                style: const TextStyle(fontSize: 13, color: ink),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _creatingAccount = !_creatingAccount),
                child: AppText(
                  _creatingAccount ? 'Sign in' : 'Create an account',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const AppText(
            'By continuing, you agree to our Terms and Privacy Policy.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, height: 1.4, color: Colors.black45),
          ),
        ],
      ),
    ),
  );

  Widget _label(String text) => AppText(
    text,
    style: const TextStyle(
      color: ink,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
  );

  InputDecoration _input(BuildContext context, String hint, IconData icon) =>
      InputDecoration(
        hintText: appString(context, hint),
        prefixIcon: Icon(icon, color: sky, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: .28),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xffe5eaf1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xffe5eaf1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: navy, width: 1.5),
        ),
      );

  Widget _shape(double size, Color color) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _startDance,
    child: AnimatedBuilder(
      animation: Listenable.merge([_shapeMotion, _danceMotion]),
      builder: (context, child) {
        final phase = _shapeMotion.value * math.pi * 2;
        final morph = math.sin(_shapeMotion.value * math.pi);
        final dance = _danceMotion.value;
        final danceBeat =
            math.sin(dance * math.pi * 4) * math.sin(dance * math.pi);
        return Transform.translate(
          offset: Offset(
            math.sin(phase) * 17 + danceBeat * 14,
            math.cos(phase) * 13 - danceBeat * 9,
          ),
          child: Transform.rotate(
            angle: math.sin(phase) * .12 + danceBeat * .15,
            child: Transform.scale(
              scale: 1 + danceBeat.abs() * .045,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(
                    size * (.28 + morph * .12),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  void _startDance() {
    if (mounted) _danceMotion.forward(from: 0);
  }

  void _stopDance() {
    if (!_danceMotion.isAnimating && _danceMotion.value == 0) return;
    _danceMotion.stop();
    _danceMotion.value = 0;
  }

  Future<void> _pickIdentityDocuments() async {
    final names = await pickVerificationDocuments();
    if (!mounted || names.isEmpty) return;
    setState(() {
      _verificationFiles.addAll(
        names.where((name) => !_verificationFiles.contains(name)),
      );
      _signupError = null;
    });
  }

  Future<void> _captureCompanyDocument() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (!mounted || image == null) return;
      setState(() {
        if (!_verificationFiles.contains(image.name)) {
          _verificationFiles.add(image.name);
        }
        _signupError = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _signupError = 'Camera access is required to capture documents.',
        );
      }
    }
  }

  Future<void> _googleSignIn() async {
    const clientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
    if (clientId.isEmpty) {
      _message('Google sign in needs GOOGLE_CLIENT_ID at build time.');
      return;
    }
    setState(() => _submitting = true);
    try {
      final signIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await signIn.initialize(clientId: clientId);
        _googleInitialized = true;
      }
      final account = await signIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw StateError('Google did not return an ID token');
      }
      await ApiClient.instance.socialSignInWithIdToken(
        provider: 'google',
        idToken: idToken,
      );
      await AccountStore.instance.refreshFromServer();
      if (mounted) widget.onAuthenticated();
    } on ApiException catch (error) {
      if (mounted) setState(() => _signupError = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _signupError = 'Google sign in failed. Try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    final passwordIsTooShort = _password.text.length < 8;
    setState(() => _passwordRejected = !valid && passwordIsTooShort);
    if (!valid) return;

    if (_creatingAccount) {
      if (_accountType == 'Freelancer' && _freelancerCategories.isEmpty) {
        setState(
          () => _signupError = 'Choose at least one freelance category.',
        );
        return;
      }
      if (_accountType == 'Company' && _verificationFiles.isEmpty) {
        setState(
          () => _signupError = 'Add company legal documents to continue.',
        );
        return;
      }
    }

    setState(() {
      _submitting = true;
      _signupError = null;
    });
    try {
      if (_creatingAccount) {
        await AccountStore.instance.register(
          type: _accountType,
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          categories: _freelancerCategories.toList(),
          hirerOptions: _hirerOptions,
          businessName: _companyName.text.trim(),
          registrationNumber: _companyRegistration.text.trim(),
          documents: _verificationFiles,
        );
      } else {
        await AccountStore.instance.signIn(
          email: _email.text.trim(),
          password: _password.text,
          remember: _rememberMe,
        );
      }
      if (mounted) widget.onAuthenticated();
    } on ApiException catch (error) {
      if (mounted) setState(() => _signupError = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _signupError = 'Could not reach the server. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _message(String text) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText(text)));
}

class _SmilePainter extends CustomPainter {
  const _SmilePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final smile = Path()
      ..moveTo(size.width * .12, size.height * .22)
      ..quadraticBezierTo(
        size.width * .5,
        size.height * 1.15,
        size.width * .88,
        size.height * .22,
      );
    canvas.drawPath(smile, paint);
  }

  @override
  bool shouldRepaint(covariant _SmilePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SneakyPainter extends CustomPainter {
  const _SneakyPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final smirk = Path()
      ..moveTo(size.width * .16, size.height * .42)
      ..cubicTo(
        size.width * .4,
        size.height * .72,
        size.width * .68,
        size.height * .8,
        size.width * .9,
        size.height * .12,
      );
    canvas.drawPath(smirk, paint);
  }

  @override
  bool shouldRepaint(covariant _SneakyPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SadPainter extends CustomPainter {
  const _SadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final frown = Path()
      ..moveTo(size.width * .12, size.height * .78)
      ..quadraticBezierTo(
        size.width * .5,
        size.height * .02,
        size.width * .88,
        size.height * .78,
      );
    canvas.drawPath(frown, paint);
  }

  @override
  bool shouldRepaint(covariant _SadPainter oldDelegate) =>
      oldDelegate.color != color;
}
