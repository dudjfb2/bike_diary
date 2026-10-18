import 'package:flutter/material.dart';
import '../../core/widgets/widgets.dart';
import '../change_password/change_password_screen.dart';
import '../login/login_screen.dart';

/// Screen 12 — User profile (FR-04, FR-10).
///
/// Uses hardcoded data per lab requirement §4.2.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Hardcoded user data (§4.2)
  static const String _userName = 'Дмитро';
  static const String _userEmail = 'dmytro@example.com';

  final _nameController = TextEditingController(text: _userName);
  final _emailController = TextEditingController(text: _userEmail);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),

          // Avatar + change photo
          Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 48,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              GhostButton(label: 'Змінити фото', onPressed: () {}),
            ],
          ),
          const SizedBox(height: 24),

          // Name field
          AppTextField(
            label: "Ім'я",
            controller: _nameController,
            prefixIcon: const Icon(Icons.person_outline),
          ),
          const SizedBox(height: 16),

          // Email field
          AppTextField(
            label: 'Електронна пошта',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(Icons.mail_outline),
          ),
          const SizedBox(height: 24),

          // Save button
          PrimaryButton(label: 'Зберегти зміни', onPressed: () {}),
          const SizedBox(height: 12),

          // Change password
          SecondaryButton(
            label: 'Змінити пароль',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
            ),
          ),
          const SizedBox(height: 12),

          // Help
          SecondaryButton(
            label: 'Довідка та підтримка',
            icon: const Icon(Icons.help_outline),
            onPressed: () {},
          ),
          const SizedBox(height: 12),

          // Logout
          DestructiveButton(
            label: 'Вийти з акаунта',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

