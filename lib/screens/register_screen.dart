// 3. Бүртгүүлэх дэлгэц

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/terms.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _hidePassword = true;
  bool _agree = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      showMessage(context, 'Үйлчилгээний нөхцөлийг уншиж, зөвшөөрнө үү');
      final ok = await showTerms(context, askAccept: true);
      if (mounted) setState(() => _agree = ok);
      return;
    }
    final error = app.register(_name.text.trim(), _phone.text.trim(), _email.text.trim(), _password.text);
    if (error != null) {
      showMessage(context, error);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
      (route) => false,
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Бүртгүүлэх'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Шинэ бүртгэл үүсгэх',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Мэдээллээ оруулаад хоол захиалж эхлээрэй',
                  style: TextStyle(color: AppColors.grey)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                decoration: _decoration('Нэр', Icons.person_outline),
                validator: (v) => (v == null || v.trim().length < 2) ? 'Нэрээ оруулна уу' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: _decoration('Утасны дугаар', Icons.phone_outlined),
                validator: (v) {
                  if (v == null || v.length != 8) return 'Утасны дугаар 8 оронтой байна';
                  if (app.phoneTaken(v)) return 'Энэ дугаар бүртгэлтэй байна. Нэвтэрч орно уу';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration('Имэйл', Icons.email_outlined),
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (!text.contains('@') || !text.contains('.')) return 'Имэйл хаяг буруу байна';
                  if (app.emailTaken(text)) return 'Энэ имэйл бүртгэлтэй байна';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: _hidePassword,
                decoration: _decoration('Нууц үг', Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(_hidePassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6) ? 'Нууц үг 6-аас дээш тэмдэгттэй байна' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password2,
                obscureText: _hidePassword,
                decoration: _decoration('Нууц үг давтах', Icons.lock_outline),
                validator: (v) => v != _password.text ? 'Нууц үг таарахгүй байна' : null,
              ),
              const SizedBox(height: 8),
              // Нөхцөлийг уншиж танилцсаны дараа л зөвшөөрнө
              Row(
                children: [
                  Checkbox(
                    value: _agree,
                    onChanged: (v) async {
                      if (v == true) {
                        final ok = await showTerms(context, askAccept: true);
                        if (mounted) setState(() => _agree = ok);
                      } else {
                        setState(() => _agree = false);
                      }
                    },
                  ),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final ok = await showTerms(context, askAccept: true);
                            if (ok && mounted) setState(() => _agree = true);
                          },
                          child: const Text(
                            'Үйлчилгээний нөхцөл',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                        ),
                        const Text('-ийг уншиж, зөвшөөрч байна', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _register,
                  child: const Text('Бүртгүүлэх', style: TextStyle(fontSize: 16)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: const Text('Бүртгэлтэй юу? Нэвтрэх'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
