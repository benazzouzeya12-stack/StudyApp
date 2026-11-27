import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _first = TextEditingController();
  final _last = TextEditingController();
  final _username = TextEditingController();
  final _country = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isRegister = false;
  bool _hidePassword = true;

  static const bg = Color(0xFF080F1E);
  static const navy = Color(0xFF14233D);
  static const mint = Color(0xFF35E0C1);
  static const coral = Color(0xFFFF806D);
  static const white = Color(0xFFF7FAFC);
  static const muted = Color(0xFF8795AA);

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _username.dispose();
    _country.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    if (_isRegister) {
      await auth.register({
        'firstName': _first.text.trim(),
        'lastName': _last.text.trim(),
        'username': _username.text.trim(),
        'email': _email.text.trim(),
        'password': _password.text,
        'country': _country.text.trim().isEmpty
            ? null
            : _country.text.trim(),
      });
    } else {
      await auth.login(
        _email.text.trim(),
        _password.text,
      );
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboard = TextInputType.text,
    bool password = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: password && _hidePassword,
          validator: validator,
          style: const TextStyle(
            color: white,
            fontSize: 14,
          ),
          cursorColor: mint,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: muted,
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icon,
              color: mint,
              size: 20,
            ),
            suffixIcon: password
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        _hidePassword = !_hidePassword;
                      });
                    },
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: muted,
                      size: 20,
                    ),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFF111D30),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFF263750),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFF263750),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: mint,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: coral,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: coral,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _brand() {
    return Column(
      children: [
        Container(
          height: 76,
          width: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF35E0C1),
                Color(0xFF159F98),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: mint.withOpacity(.25),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.timer_rounded,
            size: 43,
            color: bg,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'STUDY TIMER',
          style: TextStyle(
            color: white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'YOUR TIME. YOUR GOALS. YOUR SUCCESS.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: muted,
            fontSize: 10,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172C45),
            Color(0xFF101C30),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: mint.withOpacity(.17),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MAKE IT\nHAPPEN.',
                  style: TextStyle(
                    color: white,
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Small steps every day lead to big results.',
                  style: TextStyle(
                    color: white.withOpacity(.65),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: const [
                    Icon(
                      Icons.bolt_rounded,
                      color: mint,
                      size: 17,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'STAY FOCUSED',
                      style: TextStyle(
                        color: mint,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 105,
            width: 105,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: mint.withOpacity(.08),
              border: Border.all(
                color: mint.withOpacity(.2),
                width: 1.5,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  size: 49,
                  color: mint.withOpacity(.9),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Icon(
                    Icons.auto_awesome,
                    color: coral,
                    size: 21,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mainButton(bool loading) {
    return SizedBox(
      height: 57,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: mint,
          foregroundColor: bg,
          disabledBackgroundColor: mint.withOpacity(.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 23,
                width: 23,
                child: CircularProgressIndicator(
                  color: bg,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isRegister ? 'CREATE ACCOUNT' : 'SIGN IN',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _benefits() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _benefit(Icons.timer_outlined, 'Focus'),
        _benefit(Icons.trending_up_rounded, 'Progress'),
        _benefit(Icons.emoji_events_outlined, 'Achieve'),
      ],
    );
  }

  Widget _benefit(IconData icon, String label) {
    return Column(
      children: [
        Icon(
          icon,
          color: mint,
          size: 21,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              height: 260,
              width: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: mint.withOpacity(.055),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -120,
            child: Container(
              height: 260,
              width: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: coral.withOpacity(.035),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 25,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 470,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _brand(),
                      const SizedBox(height: 30),
                      _hero(),
                      const SizedBox(height: 28),

                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF101B2D),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withOpacity(.07),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.2),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isRegister
                                    ? 'Create your account'
                                    : 'Welcome back!',
                                style: const TextStyle(
                                  color: white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                _isRegister
                                    ? 'Start your productivity journey today.'
                                    : 'Your next productive session starts here.',
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 25),

                              if (_isRegister) ...[
                                _field(
                                  controller: _first,
                                  label: 'First name',
                                  hint: 'Enter your first name',
                                  icon: Icons.person_outline_rounded,
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? 'Required'
                                          : null,
                                ),
                                const SizedBox(height: 16),
                                _field(
                                  controller: _last,
                                  label: 'Last name',
                                  hint: 'Enter your last name',
                                  icon: Icons.person_outline_rounded,
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? 'Required'
                                          : null,
                                ),
                                const SizedBox(height: 16),
                                _field(
                                  controller: _username,
                                  label: 'Username',
                                  hint: 'Choose a username',
                                  icon: Icons.alternate_email_rounded,
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? 'Required'
                                          : null,
                                ),
                                const SizedBox(height: 16),
                                _field(
                                  controller: _country,
                                  label: 'Country',
                                  hint: 'Your country (optional)',
                                  icon: Icons.public_rounded,
                                ),
                                const SizedBox(height: 16),
                              ],

                              _field(
                                controller: _email,
                                label: 'Email address',
                                hint: 'example@email.com',
                                icon: Icons.mail_outline_rounded,
                                keyboard: TextInputType.emailAddress,
                                validator: (v) =>
                                    v == null || !v.contains('@')
                                        ? 'Enter a valid email'
                                        : null,
                              ),
                              const SizedBox(height: 16),

                              _field(
                                controller: _password,
                                label: 'Password',
                                hint: 'Enter your password',
                                icon: Icons.lock_outline_rounded,
                                password: true,
                                validator: (v) =>
                                    v == null || v.length < 6
                                        ? 'Minimum 6 characters'
                                        : null,
                              ),
                              const SizedBox(height: 20),

                              if (auth.error != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: coral.withOpacity(.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: coral.withOpacity(.25),
                                    ),
                                  ),
                                  child: Text(
                                    auth.error!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: coral,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              _mainButton(auth.loading),
                              const SizedBox(height: 20),

                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: white.withOpacity(.12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'OR',
                                      style: TextStyle(
                                        color: muted.withOpacity(.8),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: white.withOpacity(.12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    _isRegister
                                        ? 'Already have an account?'
                                        : "Don't have an account?",
                                    style: const TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: auth.loading
                                        ? null
                                        : () {
                                            setState(() {
                                              _isRegister = !_isRegister;
                                            });
                                          },
                                    child: Text(
                                      _isRegister ? 'Sign In' : 'Sign Up',
                                      style: const TextStyle(
                                        color: mint,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 27),
                      _benefits(),
                      const SizedBox(height: 28),

                      const Center(
                        child: Text(
                          'MADE FOR YOUR BEST SELF  ✦',
                          style: TextStyle(
                            color: Color(0xFF59677D),
                            fontSize: 9,
                            letterSpacing: 1.7,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
