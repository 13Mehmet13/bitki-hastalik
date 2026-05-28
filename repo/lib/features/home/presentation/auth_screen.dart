import 'package:flutter/material.dart';

import '../../../core/services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLogin = true;
  bool _busy = false;
  bool _hidePassword = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _autoLoginIfPossible();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _autoLoginIfPossible() async {
    final user = await AuthService.instance.currentUser();
    if (!mounted || user == null) return;
    Navigator.pushReplacementNamed(context, '/app');
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    String? err;
    if (_isLogin) {
      err = await AuthService.instance.login(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        rememberMe: _rememberMe,
      );
    } else {
      err = await AuthService.instance.register(
        fullName: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        rememberMe: _rememberMe,
      );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pushReplacementNamed(context, '/app');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? const Color(0xFFF2F4F7) : const Color(0xFF101828);
    final bodyColor =
        isDark ? const Color(0xFFD0D5DD) : const Color(0xFF475467);
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [
                        Color(0xFF0B1220),
                        Color(0xFF0F172A),
                        Color(0xFF111827),
                      ]
                    : const [
                        Color(0xFFD7F5E8),
                        Color(0xFFEAF7F0),
                        Color(0xFFFFFFFF),
                      ],
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                color: Color(0x5522C55E),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                color: Color(0x333B82F6),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Card(
                margin: const EdgeInsets.all(20),
                color: isDark
                    ? const Color(0xFF1E293B).withValues(alpha: 0.94)
                    : Colors.white.withValues(alpha: 0.9),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0x1A0E9F6E),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child:
                                const Icon(Icons.eco, color: Color(0xFF0E9F6E)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'PlantCare Pro',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Giriş yaparak bakım planlarını ve alarmlarını yönet.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: bodyColor,
                            ),
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<bool>(
                              value: true, label: Text('Giriş')),
                          ButtonSegment<bool>(
                              value: false, label: Text('Üye Ol')),
                        ],
                        selected: {_isLogin},
                        onSelectionChanged: (v) =>
                            setState(() => _isLogin = v.first),
                      ),
                      const SizedBox(height: 14),
                      if (!_isLogin)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Ad soyad',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                        ),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-posta',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordCtrl,
                        obscureText: _hidePassword,
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _hidePassword = !_hidePassword),
                            icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _rememberMe,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('Beni hatırla'),
                        subtitle: const Text(
                            'Bir sonraki açılışta tekrar giriş isteme'),
                        onChanged: (v) =>
                            setState(() => _rememberMe = v ?? true),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _busy ? null : _submit,
                        icon: const Icon(Icons.login),
                        label: Text(_isLogin ? 'Giriş Yap' : 'Hesap Oluştur'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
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
