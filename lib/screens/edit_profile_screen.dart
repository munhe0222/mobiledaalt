// 15. Хувийн мэдээлэл засах

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: app.currentUser?.name ?? '');
    _email = TextEditingController(text: app.currentUser?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _oldPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final error = app.updateProfile(_name.text.trim(), _email.text.trim(), _oldPassword.text, _newPassword.text);
    if (error != null) {
      showMessage(context, error);
      return;
    }
    showMessage(context, 'Мэдээлэл хадгалагдлаа');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Хувийн мэдээлэл'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDecoration(),
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Нэр', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Нэрээ оруулна уу' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: app.currentUser?.phone ?? '',
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Утасны дугаар (өөрчлөх боломжгүй)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Имэйл', border: OutlineInputBorder()),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      return (!t.contains('@') || !t.contains('.')) ? 'Имэйл буруу байна' : null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Нууц үг солих', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Солихгүй бол хоосон орхино уу',
                      style: TextStyle(color: AppColors.grey, fontSize: 12)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _oldPassword,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Одоогийн нууц үг', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _newPassword,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Шинэ нууц үг', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton(onPressed: _save, child: const Text('Хадгалах')),
            ),
          ],
        ),
      ),
    );
  }
}
