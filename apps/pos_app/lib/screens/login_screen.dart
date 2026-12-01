import 'dart:async';

import 'package:core/api/api.dart';
import 'package:core/atria_pos_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../di/pos_composition.dart';
import '../theme/atria_touch_targets.dart';
import '../widgets/atria_appearance_icon_button.dart';
import '../widgets/atria_bordered_panel.dart';
import '../widgets/atria_text_formatters.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.composition,
    required this.onLoggedIn,
  });

  final PosComposition composition;
  final VoidCallback onLoggedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userIdController = TextEditingController();
  final _pinController = TextEditingController();
  final _pinFocus = FocusNode();
  bool _loading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _userIdController.addListener(_clearError);
    _pinController.addListener(_clearError);
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _pinController.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    final result = await widget.composition.authService.login(
      widget.composition.requireStoreId,
      LoginRequest(
        username: _userIdController.text.trim(),
        pin: _pinController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    switch (result) {
      case ApiSuccess<LoginResponse>():
        widget.onLoggedIn();
      case ApiFailure<LoginResponse>(error: final e):
        setState(() => _errorMessage = e.message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLow,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AtriaBorderedPanel(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        kAppName,
                        style: textTheme.headlineSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Iniciar sesión',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        key: const Key('login_user_id_field'),
                        controller: _userIdController,
                        decoration: touchTextFieldDecoration(
                          labelText: 'Usuario',
                        ).copyWith(
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        textInputAction: TextInputAction.next,
                        inputFormatters: [LatinNWithoutEnyeFormatter()],
                        onSubmitted: (_) => _pinFocus.requestFocus(),
                        autofocus: true,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('login_pin_field'),
                        controller: _pinController,
                        focusNode: _pinFocus,
                        decoration: touchTextFieldDecoration(
                          labelText: 'PIN',
                        ).copyWith(
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onSubmitted: (_) {
                          if (!_loading) unawaited(_login());
                        },
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('login_button'),
                        onPressed: _loading ? null : _login,
                        style: atriaFilledButtonStyle(
                          cs: scheme,
                          background: scheme.primary,
                          foreground: scheme.onPrimary,
                          padding: touchPadding(horizontal: 20),
                        ),
                        child: _loading
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : const Text('Entrar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 16,
            child: const AtriaAppearanceIconButton(
              buttonKey: Key('login_appearance_button'),
            ),
          ),
        ],
      ),
    );
  }
}