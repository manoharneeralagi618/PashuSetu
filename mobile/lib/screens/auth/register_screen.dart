import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/labels.dart';
import '../../state/session.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _village = TextEditingController();
  final _district = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _village, _district, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await context.read<SessionState>().register(
          email: _email.text,
          password: _password.text,
          fullName: _name.text,
          phone: _phone.text,
          village: _village.text,
          district: _district.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      showMessage(context, errorText(context.t, err));
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    String? required(String? v) => (v ?? '').trim().isEmpty ? t.fieldRequired : null;
    return Scaffold(
      appBar: AppBar(title: Text(t.createAccount)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LanguagePicker(),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: t.fullName, prefixIcon: const Icon(Icons.person_outline)),
                  validator: required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: t.phone, prefixIcon: const Icon(Icons.phone_outlined)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _village,
                        decoration: InputDecoration(labelText: t.village),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _district,
                        decoration: InputDecoration(labelText: t.district),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: t.email, prefixIcon: const Icon(Icons.email_outlined)),
                  validator: (v) => (v ?? '').contains('@') ? null : t.invalidEmail,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(labelText: t.password, prefixIcon: const Icon(Icons.lock_outline)),
                  validator: (v) => (v ?? '').length >= 6 ? null : t.passwordTooShort,
                ),
                const SizedBox(height: 24),
                PrimaryButton(label: t.createAccount, busy: _busy, onPressed: _submit),
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.haveAccount)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
