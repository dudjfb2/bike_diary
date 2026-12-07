import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_config.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/analytics_service.dart';
import '../../../data/services/crashlytics_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../core/validators.dart';
import '../../core/widgets/widgets.dart';
import '../bikes/bikes_screen.dart';
import '../change_password/change_password_screen.dart';
import '../help/help_support_screen.dart';
import '../login/login_screen.dart';

/// Screen 12 — Profile Screen (FR-04, FR-10).
///
/// Implements user profile management using Firebase Auth:
/// - Displays real user name, email, and photo URL
/// - Profile picture modification with preset HTTPS options or custom URL preview
/// - Display name update with form validation
/// - Password change navigation
/// - Crashlytics error generation test controls
/// - Sign out with confirmation dialog
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  bool _isLoading = false;

  // Predefined HTTPS avatar options for cyclists
  static const List<String> _presetAvatars = [
    'https://images.unsplash.com/photo-1544717305-2782549b5136?w=200',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
    'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=200',
  ];

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView('ProfileScreen');
    final user = AuthRepository.instance.currentUser;
    _nameController = TextEditingController(text: user?.displayName ?? 'Велосипедист');
    _emailController = TextEditingController(text: user?.email ?? 'user@example.com');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await context.read<AuthProvider>().updateDisplayName(_nameController.text.trim());
      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Профіль успішно оновлено!'),
            backgroundColor: Colors.teal,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        final errorMsg = context.read<AuthProvider>().errorMessage ?? 'Помилка оновлення';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final errorMessage = AuthRepository.mapFirebaseError(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showChangePhotoDialog() {
    String selectedUrl = AuthRepository.instance.currentUser?.photoURL ?? _presetAvatars.first;
    final customUrlController = TextEditingController();
    final dialogFormKey = GlobalKey<FormState>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: dialogFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Вибір фото профілю',
                            style: Theme.of(modalContext).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Current Preview
                      Center(
                        child: CircleAvatar(
                          radius: 44,
                          backgroundColor: Theme.of(modalContext).colorScheme.primaryContainer,
                          backgroundImage: NetworkImage(selectedUrl),
                          onBackgroundImageError: (exception, stackTrace) {},
                          child: selectedUrl.isEmpty
                              ? const Icon(Icons.person, size: 44)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Оберіть із готових зображень:',
                        style: Theme.of(modalContext).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),

                      // Preset avatars horizontal list
                      SizedBox(
                        height: 70,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _presetAvatars.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final avatarUrl = _presetAvatars[index];
                            final isSelected = selectedUrl == avatarUrl;
                            return GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  selectedUrl = avatarUrl;
                                  customUrlController.clear();
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundImage: NetworkImage(avatarUrl),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Або введіть власне HTTPS-посилання:',
                        style: Theme.of(modalContext).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),

                      // Custom HTTPS URL input
                      TextFormField(
                        controller: customUrlController,
                        decoration: InputDecoration(
                          hintText: 'https://example.com/avatar.jpg',
                          prefixIcon: const Icon(Icons.link),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.check),
                            tooltip: 'Попередній перегляд',
                            onPressed: () {
                              if (customUrlController.text.trim().startsWith('https://')) {
                                setModalState(() {
                                  selectedUrl = customUrlController.text.trim();
                                });
                              }
                            },
                          ),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onChanged: (val) {
                          if (val.trim().startsWith('https://')) {
                            setModalState(() {
                              selectedUrl = val.trim();
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 20),

                      PrimaryButton(
                        label: 'Застосувати фото',
                        onPressed: () async {
                          Navigator.of(ctx).pop();
                          setState(() => _isLoading = true);
                          try {
                            await context.read<AuthProvider>().updatePhotoUrl(selectedUrl);
                            scaffoldMessenger.showSnackBar(
                              const SnackBar(
                                content: Text('Фото профілю успішно оновлено!'),
                                backgroundColor: Colors.teal,
                              ),
                            );
                          } catch (e) {
                            scaffoldMessenger.showSnackBar(
                              SnackBar(
                                content: Text(AuthRepository.mapFirebaseError(e)),
                                backgroundColor: errorColor,
                              ),
                            );
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Вихід з акаунта'),
        content: const Text('Ви впевнені, що хочете вийти зі свого облікового запису?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    setState(() => _isLoading = true);

    try {
      await authProvider.signOut();
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(AuthRepository.mapFirebaseError(e)),
          backgroundColor: errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _triggerTestCrashlyticsError({required bool fatal}) async {
    try {
      if (fatal) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Генерація фатальної помилки Crashlytics...'),
            duration: Duration(seconds: 2),
          ),
        );
        CrashlyticsService.instance.generateTestCrash();
      } else {
        throw Exception('Тестова нефатальна помилка (Firebase Crashlytics Test) для звіту ЛР№4');
      }
    } catch (error, stackTrace) {
      await CrashlyticsService.instance.recordError(
        error,
        stackTrace,
        reason: 'Лабораторна робота №4: Тестування фіксації помилок',
        fatal: fatal,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Помилку (${fatal ? "фатальну" : "нефатальну"}) надіслано в Crashlytics!'),
          backgroundColor: Colors.teal,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentUser = AuthRepository.instance.currentUser;
    final currentPhotoUrl = currentUser?.photoURL;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Form(
        key: _formKey,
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
                  backgroundImage: currentPhotoUrl != null && currentPhotoUrl.isNotEmpty
                      ? NetworkImage(currentPhotoUrl)
                      : null,
                  child: currentPhotoUrl == null || currentPhotoUrl.isEmpty
                      ? Icon(
                          Icons.person,
                          size: 48,
                          color: colorScheme.onPrimaryContainer,
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                GhostButton(
                  label: 'Змінити фото',
                  onPressed: _isLoading ? null : _showChangePhotoDialog,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Name field
            AppFormField(
              label: "Ім'я користувача",
              controller: _nameController,
              enabled: !_isLoading,
              prefixIcon: const Icon(Icons.person_outline),
              validator: Validators.name,
            ),
            const SizedBox(height: 16),

            // Email field (read-only in Firebase Auth profile view)
            AppFormField(
              label: 'Електронна пошта (Firebase Auth)',
              controller: _emailController,
              enabled: false,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline),
            ),
            const SizedBox(height: 20),

            // Push Notifications Switch (saved locally via SharedPreferences / SettingsProvider)
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SwitchListTile(
                title: const Text('Push-сповіщення (SharedPreferences)'),
                subtitle: const Text('Нагадування про заплановані поїздки та ТО'),
                value: context.watch<SettingsProvider>().pushNotifications,
                onChanged: (val) {
                  context.read<SettingsProvider>().setPushNotifications(val);
                },
              ),
            ),
            const SizedBox(height: 12),

            // Перемикач світлої / системної / темної теми
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Тема оформлення',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment<String>(
                        value: 'light',
                        label: Text('Світла'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment<String>(
                        value: 'system',
                        label: Text('Авто'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment<String>(
                        value: 'dark',
                        label: Text('Темна'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {context.watch<SettingsProvider>().themeMode},
                    onSelectionChanged: (selection) {
                      context
                          .read<SettingsProvider>()
                          .setThemeMode(selection.first);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Save button
            PrimaryButton(
              label: 'Зберегти зміни',
              isLoading: _isLoading,
              onPressed: _saveProfile,
            ),
            const SizedBox(height: 12),

            // Change password
            SecondaryButton(
              label: 'Змінити пароль',
              onPressed: _isLoading
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ChangePasswordScreen(),
                        ),
                      ),
            ),
            const SizedBox(height: 12),

            // Мої велосипеди (Гараж)
            OutlinedButton.icon(
              icon: const Icon(Icons.garage_outlined),
              label: const Text('Мої велосипеди (Гараж)'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BikesScreen()),
              ),
            ),
            const SizedBox(height: 12),

            // Довідка та підтримка (FAQ)
            OutlinedButton.icon(
              icon: const Icon(Icons.help_outline),
              label: const Text('Довідка та підтримка (FAQ)'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              ),
            ),
            const SizedBox(height: 16),

            // Crashlytics testing card (Lab requirement 2)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bug_report_outlined, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Тестування Crashlytics (ЛР №4)',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Згенеруйте помилку для перевірки відображення у звітах Firebase Crashlytics.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _triggerTestCrashlyticsError(fatal: false),
                          child: const Text('Нефатальна помилка'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _triggerTestCrashlyticsError(fatal: true),
                          child: const Text('Тестовий збій'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Logout
            DestructiveButton(
              label: 'Вийти з акаунта',
              isLoading: _isLoading,
              onPressed: _signOut,
            ),
            const SizedBox(height: 16),

            // Інформація про активне середовище (ЛР №7)
            Center(
              child: Text(
                '${AppConfig.current.appTitle} • Середовище: ${AppConfig.current.environmentLabel}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
