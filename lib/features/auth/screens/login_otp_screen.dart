import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../auth_notifier.dart';

class LoginOtpScreen extends ConsumerStatefulWidget {
  const LoginOtpScreen({super.key, required this.email});
  final String email;

  @override
  ConsumerState<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends ConsumerState<LoginOtpScreen>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _loading = false;
  String? _errorMessage;
  bool _isBlocked = false;
  int _countdown = 300; // 5 minutes OTP validity
  int _blockCountdown = 0;
  Timer? _timer;
  Timer? _blockTimer;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 12).chain(
      CurveTween(curve: Curves.elasticIn),
    ).animate(_shakeController);

    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  void _startCountdown() {
    _countdown = 300;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown <= 0) {
        t.cancel();
        setState(() {});
        return;
      }
      setState(() => _countdown--);
    });
  }

  void _startBlockTimer(int seconds) {
    _blockCountdown = seconds;
    _blockTimer?.cancel();
    _blockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_blockCountdown <= 0) {
        t.cancel();
        setState(() => _isBlocked = false);
        return;
      }
      setState(() => _blockCountdown--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _blockTimer?.cancel();
    _shakeController.dispose();
    for (final c in _controllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    super.dispose();
  }

  String get _otpValue => _controllers.map((c) => c.text).join();
  bool get _otpComplete => _otpValue.length == 6;
  bool get _expired => _countdown <= 0;

  String get _countdownText {
    final m = _countdown ~/ 60;
    final s = _countdown % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _onDigitChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (_otpComplete && !_loading && !_expired && !_isBlocked) {
      _submit();
    }
  }

  void _onKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  void _clearFields() {
    for (final c in _controllers) { c.clear(); }
    _focusNodes[0].requestFocus();
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _errorMessage = null; });

    final result = await ref.read(authNotifierProvider.notifier)
        .verifyOtp(widget.email, _otpValue);

    if (!mounted) return;
    setState(() => _loading = false);

    switch (result) {
      case OtpVerifySuccess():
        break; // Router redirects automatically
      case OtpVerifyInvalid():
        _shakeController.forward(from: 0);
        _clearFields();
        setState(() => _errorMessage = 'Código incorrecto. Intenta de nuevo.');
      case OtpVerifyExpired():
        _clearFields();
        setState(() {
          _countdown = 0;
          _errorMessage = 'El código expiró. Solicita uno nuevo.';
        });
      case OtpVerifyTooManyAttempts(:final retryAfter):
        setState(() { _isBlocked = true; _errorMessage = null; });
        _startBlockTimer(retryAfter);
      case OtpVerifyError():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sin conexión. Intenta nuevamente.')),
        );
    }
  }

  Future<void> _resend() async {
    _clearFields();
    setState(() => _errorMessage = null);
    await ref.read(authNotifierProvider.notifier).requestOtp(widget.email);
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificación'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text('Ingresa el código', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium,
                  children: [
                    const TextSpan(text: 'Enviamos un código a '),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Text(
                      'Modo demo — ingresa cualquier 6 dígitos',
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: AppColors.warning),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // OTP fields with shake animation
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_shakeAnimation.value * ((_shakeController.value ~/ 0.1) % 2 == 0 ? 1 : -1), 0),
                  child: child,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) => _OtpDigitField(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    enabled: !_loading && !_expired && !_isBlocked,
                    onChanged: (v) => _onDigitChanged(i, v),
                    onKeyEvent: (e) => _onKeyEvent(i, e),
                  )),
                ),
              ),
              const SizedBox(height: 20),
              // Countdown / Expiry / Block timer
              if (_isBlocked)
                _StatusBanner(
                  icon: Icons.lock_clock_outlined,
                  color: AppColors.error,
                  text: 'Demasiados intentos. Espera ${_blockCountdown}s antes de intentar de nuevo.',
                )
              else if (_expired)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatusBanner(
                      icon: Icons.timer_off_outlined,
                      color: AppColors.warning,
                      text: 'El código expiró.',
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _resend,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Reenviar código'),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'El código expira en $_countdownText',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                _StatusBanner(
                  icon: Icons.info_outline,
                  color: AppColors.error,
                  text: _errorMessage!,
                ),
              ],
              const Spacer(),
              if (_loading)
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpDigitField extends StatelessWidget {
  const _OtpDigitField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onChanged,
    required this.onKeyEvent,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final ValueChanged<KeyEvent> onKeyEvent;

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: onKeyEvent,
      child: SizedBox(
        width: 46,
        height: 56,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.icon,
    required this.color,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
