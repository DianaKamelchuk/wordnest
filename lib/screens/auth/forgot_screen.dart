import 'package:flutter/material.dart';
import '../../data/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/password_field.dart';

class ForgotScreen extends StatefulWidget {
  final AuthService auth;
  const ForgotScreen({super.key, required this.auth});

  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _found = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_found) {
      final exists = await widget.auth.userExists(_email.text);
      if (!mounted) return;
      if (!exists) {
        setState(() => _error = 'Акаунт з таким email не знайдено');
        return;
      }
      setState(() {
        _found = true;
        _error = null;
      });
    } else {
      await widget.auth.resetPassword(_email.text, _password.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль змінено. Увійди з новим паролем')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Відновлення пароля',
      subtitle: _found
          ? 'Акаунт знайдено. Придумай новий пароль'
          : 'Введи email, з яким реєструвалась',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              readOnly: _found,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            if (_found) ...[
              const SizedBox(height: 14),
              PasswordField(
                controller: _password,
                label: 'Новий пароль',
                validator: Validators.password,
              ),
            ],
            const SizedBox(height: 18),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _submit,
                child: Text(_found ? 'Зберегти пароль' : 'Відновити пароль'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Повернутися до входу'),
            ),
          ],
        ),
      ),
    );
  }
}