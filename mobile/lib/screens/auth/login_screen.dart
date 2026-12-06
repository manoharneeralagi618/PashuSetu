import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../state/session.dart';
import '../../widgets/common.dart';
import '../../widgets/pashusetu_emblem.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await context.read<SessionState>().signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) showMessage(context, errorText(context.t, err));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LanguagePicker(),
                  const SizedBox(height: 24),
                  const Center(child: PashuSetuEmblem(size: 88)),
                  const SizedBox(height: 16),
                  Text(
                    t.appName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.onSurface),
                  ),
                  Text(
                    t.tagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(labelText: t.email, prefixIcon: const Icon(Icons.email_outlined)),
                    validator: (v) => (v ?? '').contains('@') ? null : t.invalidEmail,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: _hide,
                    autofillHints: const [AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: t.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) => (v ?? '').length >= 6 ? null : t.passwordTooShort,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(label: _busy ? t.signingIn : t.signIn, busy: _busy, onPressed: _submit),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: Text(t.newFarmer),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three-way language switch: English, Kannada, Hindi.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'en', label: Text('English')),
        ButtonSegment(value: 'kn', label: Text('ಕನ್ನಡ')),
        ButtonSegment(value: 'hi', label: Text('हिन्दी')),
      ],
      selected: {session.language},
      showSelectedIcon: false,
      onSelectionChanged: (s) => session.changeLanguage(s.first),
    );
  }
}
