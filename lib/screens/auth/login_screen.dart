import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/auth_store.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _showPassword = false;
  String _role = 'Buyer';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final error = _register
        ? await AuthStore.instance.register(
            _name.text,
            _email.text,
            _password.text,
            role: _role,
          )
        : await AuthStore.instance.signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Future<void> _continueAs(String role) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (role == 'Seller') {
        await AuthStore.instance.continueAsSeller();
      } else {
        await AuthStore.instance.continueAsBuyer();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this account.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 25, 26, 28),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Container(
                  height: 84,
                  width: 84,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Image.asset(
                    'assets/images/csucc_marketplace_icon.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.storefront_rounded,
                      size: 46,
                      color: AppColors.primary,
                    ),
                  ),
                )),
                const SizedBox(height: 18),
                const Text('CampusMart',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkGreen,
                    )),
                const SizedBox(height: 7),
                Text(
                  _register ? 'Create your account' : 'Sign in to continue',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 14),
                ),
                const SizedBox(height: 28),
                if (_register) ...[
                  const _Label('Full name'),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(hintText: 'Enter your full name'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter your name.' : null,
                  ),
                  const SizedBox(height: 15),
                  const _Label('Account type'),
                  Row(children: [
                    Expanded(child: _RoleOption(
                      label: 'Buyer', selected: _role == 'Buyer',
                      onTap: () => setState(() => _role = 'Buyer'),
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: _RoleOption(
                      label: 'Seller', selected: _role == 'Seller',
                      onTap: () => setState(() => _role = 'Seller'),
                    )),
                  ]),
                  const SizedBox(height: 15),
                ],
                const _Label('Email'),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    hintText: 'Enter your email address',
                  ),
                  validator: (value) => value == null ||
                      !value.contains('@') || !value.contains('.')
                      ? 'Enter a valid email.' : null,
                ),
                const SizedBox(height: 16),
                const _Label('Password'),
                TextFormField(
                  controller: _password,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    suffixIcon: IconButton(
                      icon: Icon(_showPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () => setState(
                          () => _showPassword = !_showPassword),
                    ),
                  ),
                  validator: (value) => value == null || value.length < 6
                      ? 'Use at least 6 characters.' : null,
                ),
                const SizedBox(height: 22),
                SizedBox(height: 50,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_register ? 'Create Account' : 'Sign In'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _busy ? null : () {
                    setState(() => _register = !_register);
                    _form.currentState?.reset();
                    _password.clear();
                  },
                  child: Text(_register
                      ? 'Already have an account? Sign in'
                      : 'New here? Create an account'),
                ),
                const SizedBox(height: 13),
                const Divider(height: 1),
                const SizedBox(height: 15),
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: _busy ? null : () => _continueAs('Buyer'),
                    child: const Text('Continue as Buyer'),
                  )),
                  const SizedBox(width: 9),
                  Expanded(child: OutlinedButton(
                    onPressed: _busy ? null : () => _continueAs('Seller'),
                    child: const Text('Continue as Seller'),
                  )),
                ]),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
  );
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({required this.label, required this.selected,
    required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      backgroundColor: selected ? AppColors.lightGreen : Colors.white,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    ),
    child: Text(label),
  );
}
