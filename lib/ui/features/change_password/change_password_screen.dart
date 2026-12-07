import 'package:flutter/material.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/analytics_service.dart';
import '../../core/validators.dart';
import '../../core/widgets/widgets.dart';
import '../login/login_screen.dart';

/// Screen 13 — Change Password Screen (FR-05).
///
/// Validates new password strength and matching confirmation, re-authenticates
/// with current password, handles `requires-recent-login` scenarios, and
/// updates credentials through [AuthRepository.changePassword].
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView('ChangePasswordScreen');
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthRepository.instance.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пароль успішно змінено!'),
          backgroundColor: Colors.teal,
          duration: Duration(seconds: 3),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      final errorMessage = AuthRepository.mapFirebaseError(e);

      // Check for requires-recent-login condition
      if (e.toString().contains('requires-recent-login')) {
        _showRecentLoginDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showRecentLoginDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Потрібен повторний вхід'),
        content: const Text(
          'Операція зміни пароля є критичною з міркувань безпеки. '
          'Ваш попередній сеанс застарів. Будь ласка, виконайте повторний вхід.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AuthRepository.instance.signOut();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            child: const Text('Увійти знову'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Зміна пароля'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Current Password Field
                AppFormField(
                  label: 'Поточний пароль',
                  controller: _currentController,
                  obscureText: _obscureCurrent,
                  enabled: !_isLoading,
                  prefixIcon: const Icon(Icons.lock_outline),
                  validator: (v) => Validators.required(v, 'Поточний пароль'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureCurrent
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                ),
                const SizedBox(height: 16),

                // New Password Field
                AppFormField(
                  label: 'Новий пароль',
                  controller: _newController,
                  obscureText: _obscureNew,
                  enabled: !_isLoading,
                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                  validator: Validators.password,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                const SizedBox(height: 16),

                // Confirm New Password Field
                AppFormField(
                  label: 'Повторіть новий пароль',
                  controller: _confirmController,
                  obscureText: _obscureConfirm,
                  enabled: !_isLoading,
                  prefixIcon: const Icon(Icons.check_circle_outline),
                  validator: Validators.confirmPassword(_newController),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Новий пароль має бути не менше 8 символів, містити літери та цифри.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 24),

                // Submit Button
                PrimaryButton(
                  label: 'Зберегти новий пароль',
                  isLoading: _isLoading,
                  onPressed: _changePassword,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
