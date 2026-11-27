
import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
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

  static const Color purple = Color(0xFF7546E8);
  static const Color deepPurple = Color(0xFF281568);
  static const Color lavender = Color(0xFFF4F0FF);

  @override
  void dispose() {
    for (final c in [
      _first,
      _last,
      _username,
      _country,
      _email,
      _password
    ]) {
      c.dispose();
    }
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

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire';
    }
    return null;
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool password = false,
    bool optional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: password && _hidePassword,
      style: const TextStyle(
        color: deepPurple,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: deepPurple.withOpacity(0.48),
          fontSize: 14,
        ),
        prefixIcon: Icon(
          icon,
          color: purple,
          size: 21,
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
            color: purple,
          ),
        )
            : null,
        filled: true,
        fillColor: const Color(0xFFFAF8FF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFE2D8FF),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFE2D8FF),
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: purple,
            width: 1.7,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.redAccent,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.redAccent,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 25, 24, 35),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF6940D9),
            Color(0xFF332078),
            Color(0xFF211254),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(45),
          bottomRight: Radius.circular(45),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Logo
          Container(
            height: 76,
            width: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.13),
              border: Border.all(
                color: Colors.white.withOpacity(0.35),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.timer_rounded,
              size: 49,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 13),

          const Text(
            'Study Timer',
            style: TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Focus  •  Study  •  Achieve',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 22),

          // Study illustration made with Flutter icons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _decorationIcon(
                Icons.menu_book_rounded,
                55,
                const Color(0xFFD8C5FF),
              ),
              const SizedBox(width: 17),
              Container(
                height: 95,
                width: 95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.13),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.alarm_rounded,
                  color: Colors.white,
                  size: 66,
                ),
              ),
              const SizedBox(width: 17),
              _decorationIcon(
                Icons.local_cafe_rounded,
                48,
                const Color(0xFFE3D7FF),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Your journey to success starts here ✨',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _decorationIcon(
      IconData icon,
      double size,
      Color color,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Icon(
        icon,
        size: size,
        color: color,
      ),
    );
  }

  Widget _buildMainButton(bool loading) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: loading ? null : _submit,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF9564FF),
                Color(0xFF6738D5),
                Color(0xFF4825B2),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.28),
                blurRadius: 15,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Center(
            child: loading
                ? const SizedBox(
              height: 23,
              width: 23,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isRegister ? "S'inscrire" : 'Se connecter',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: lavender,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          22,
                          27,
                          22,
                          28,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: purple.withOpacity(0.09),
                                blurRadius: 25,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  _isRegister
                                      ? 'Create Account ✨'
                                      : 'Welcome Back !',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: deepPurple,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  _isRegister
                                      ? 'Join us and start your study journey'
                                      : 'Log in to continue your study journey 💜',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: deepPurple.withOpacity(0.65),
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 27),

                                if (_isRegister) ...[
                                  _buildField(
                                    controller: _first,
                                    hint: 'First name',
                                    icon: Icons.person_outline_rounded,
                                    validator: _required,
                                  ),
                                  const SizedBox(height: 14),

                                  _buildField(
                                    controller: _last,
                                    hint: 'Last name',
                                    icon: Icons.person_outline_rounded,
                                    validator: _required,
                                  ),
                                  const SizedBox(height: 14),

                                  _buildField(
                                    controller: _username,
                                    hint: 'Username',
                                    icon: Icons.alternate_email_rounded,
                                    validator: _required,
                                  ),
                                  const SizedBox(height: 14),

                                  _buildField(
                                    controller: _country,
                                    hint: 'Country (optional)',
                                    icon: Icons.public_rounded,
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                _buildField(
                                  controller: _email,
                                  hint: 'Email address',
                                  icon: Icons.mail_outline_rounded,
                                  keyboardType:
                                  TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null ||
                                        !value.contains('@')) {
                                      return 'Email invalide';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 14),

                                _buildField(
                                  controller: _password,
                                  hint: 'Password',
                                  icon: Icons.lock_outline_rounded,
                                  password: true,
                                  validator: (value) {
                                    if (value == null ||
                                        value.length < 6) {
                                      return '6 caracteres minimum';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 20),

                                if (auth.error != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.07),
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          color: Colors.redAccent,
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            auth.error!,
                                            style: const TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                _buildMainButton(auth.loading),

                                const SizedBox(height: 20),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: purple.withOpacity(0.2),
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 13,
                                      ),
                                      child: Text(
                                        'OR',
                                        style: TextStyle(
                                          color: deepPurple.withOpacity(0.6),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: purple.withOpacity(0.2),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                // No social login buttons here:
                                // the current project does not implement
                                // Google or GitHub authentication.

                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                    WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        _isRegister
                                            ? 'Already have an account? '
                                            : "Don't have an account? ",
                                        style: TextStyle(
                                          color:
                                          deepPurple.withOpacity(0.7),
                                          fontSize: 13,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: auth.loading
                                            ? null
                                            : () {
                                          setState(() {
                                            _isRegister =
                                            !_isRegister;
                                          });
                                        },
                                        child: Text(
                                          _isRegister
                                              ? 'Sign In'
                                              : 'Sign Up',
                                          style: const TextStyle(
                                            color: purple,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Text(
                          'Made with 💜 for better studying',
                          style: TextStyle(
                            color: deepPurple.withOpacity(0.55),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


