import 'dart:convert';
import 'dart:io' show Directory, File;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:provider/provider.dart';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/lock_provider.dart';
import '../providers/settings_provider.dart';
import '../services/database_helper.dart';
import '../utils/l10n.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _importJsonController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _customCategoryController.dispose();
    _importJsonController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Modal Bottom Sheet Handlers ---

  void _showProfileModal(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user != null) {
      _nameController.text = user['name'] as String;
    }

    showDialog(
      context: context,
      builder: (context) {
        final profileKey = GlobalKey<FormState>();
        return Dialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: profileKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModalHeader(L10n.tr(context, 'account_profile'), context),
                  const SizedBox(height: 20),
                  _buildLabel(L10n.tr(context, 'display_name')),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 14,
                    ),
                    decoration: _buildInputDecoration(""),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return L10n.tr(context, 'name_required');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!profileKey.currentState!.validate()) return;
                        final success = await authProvider.updateProfileName(
                          _nameController.text.trim(),
                        );
                        if (mounted) Navigator.of(context).pop();
                        if (success && mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                L10n.tr(this.context, 'profile_name_updated'),
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB8F4D2),
                        foregroundColor: const Color(0xFF162033),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        L10n.tr(context, 'update_profile'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showChangePasswordModal(BuildContext context) {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    showDialog(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        bool obscureText = true;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final suffixIcon = IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF94A3B8),
                size: 20,
              ),
              onPressed: () {
                setModalState(() {
                  obscureText = !obscureText;
                });
              },
            );

            return Dialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModalHeader(
                        L10n.tr(context, 'change_password'),
                        context,
                      ),
                      const SizedBox(height: 20),
                      _buildLabel(L10n.tr(context, 'current_password')),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _currentPasswordController,
                        obscureText: obscureText,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(
                          "",
                          suffixIcon: suffixIcon,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return L10n.tr(context, 'current_password_required');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildLabel(L10n.tr(context, 'new_password')),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: obscureText,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(
                          "",
                          suffixIcon: suffixIcon,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return L10n.tr(context, 'new_password_required');
                          }
                          if (value.length < 6) {
                            return L10n.tr(context, 'password_min_length');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildLabel(L10n.tr(context, 'confirm_password')),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: obscureText,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(
                          "",
                          suffixIcon: suffixIcon,
                        ),
                        validator: (value) {
                          if (value != _newPasswordController.text) {
                            return L10n.tr(context, 'passwords_do_not_match');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final authProvider = Provider.of<AuthProvider>(
                              context,
                              listen: false,
                            );
                            final success = await authProvider.updatePassword(
                              _currentPasswordController.text,
                              _newPasswordController.text,
                            );
                            if (mounted) Navigator.of(context).pop();
                            if (success && mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    L10n.tr(
                                      this.context,
                                      'password_updated_success',
                                    ),
                                  ),
                                ),
                              );
                            } else if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    L10n.tr(
                                      this.context,
                                      'password_update_failed',
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB8F4D2),
                            foregroundColor: const Color(0xFF162033),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            L10n.tr(context, 'update_password'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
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

  void _showPreferencesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer<SettingsProvider>(
          builder: (context, settings, _) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModalHeader(
                    L10n.tr(context, 'app_preferences'),
                    context,
                  ),
                  const SizedBox(height: 20),

                  // Currency dropdown
                  _buildLabel(L10n.tr(context, 'primary_currency')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: settings.currency,
                    dropdownColor: Theme.of(context).colorScheme.surface,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: _buildInputDecoration(""),
                    items: const [
                      DropdownMenuItem(
                        value: 'IQD',
                        child: Text("IQD (Iraqi Dinar)"),
                      ),
                      DropdownMenuItem(value: 'USD', child: Text("USD (\$)")),
                      DropdownMenuItem(value: 'EUR', child: Text("EUR (€)")),
                    ],
                    onChanged: (val) {
                      if (val != null) settings.setCurrency(val);
                    },
                  ),

                  const SizedBox(height: 20),

                  // Language dropdown
                  _buildLabel(L10n.tr(context, 'language')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: settings.language,
                    dropdownColor: Theme.of(context).colorScheme.surface,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: _buildInputDecoration(""),
                    items: [
                      DropdownMenuItem(
                        value: 'ku',
                        child: Text(L10n.tr(context, 'kurdish_sorani')),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(L10n.tr(context, 'english')),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) settings.setLanguage(val);
                    },
                  ),

                  const SizedBox(height: 20),

                  // Theme mode dropdown
                  _buildLabel(L10n.tr(context, 'app_theme')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ThemeMode>(
                    value: settings.themeMode,
                    dropdownColor: Theme.of(context).colorScheme.surface,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: _buildInputDecoration(""),
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(L10n.tr(context, 'light_theme')),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(L10n.tr(context, 'dark_theme')),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(L10n.tr(context, 'system_default')),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) settings.setThemeMode(val);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLanguageModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer<SettingsProvider>(
          builder: (context, settings, _) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final primaryColor =
                isDark ? const Color(0xFFB8F4D2) : const Color(0xFF10B981);

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModalHeader(
                    L10n.tr(context, 'select_language'),
                    context,
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: settings.language == 'ku'
                        ? primaryColor.withOpacity(0.12)
                        : Colors.transparent,
                    leading: const Text("🇮🇶", style: TextStyle(fontSize: 24)),
                    title: const Text(
                      "کوردی (سۆرانی)",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: settings.language == 'ku'
                        ? Icon(Icons.check_circle, color: primaryColor)
                        : null,
                    onTap: () {
                      settings.setLanguage('ku');
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: settings.language == 'en'
                        ? primaryColor.withOpacity(0.12)
                        : Colors.transparent,
                    leading: const Text("🇬🇧", style: TextStyle(fontSize: 24)),
                    title: const Text(
                      "English",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: settings.language == 'en'
                        ? Icon(Icons.check_circle, color: primaryColor)
                        : null,
                    onTap: () {
                      settings.setLanguage('en');
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCategoryManagerModal(BuildContext context) {
    IconData selectedIcon = Icons.stars;
    final List<IconData> selectableIcons = [
      Icons.stars,
      Icons.shopping_bag,
      Icons.local_dining,
      Icons.directions_car,
      Icons.home,
      Icons.receipt_long,
      Icons.music_note,
      Icons.favorite,
      Icons.menu_book,
      Icons.flight,
      Icons.work,
      Icons.card_giftcard,
      Icons.attach_money,
      Icons.pets,
      Icons.devices,
      Icons.local_cafe,
      Icons.sports_soccer,
      Icons.savings,
    ];

    showDialog(
      context: context,
      builder: (context) {
        final categoryKey = GlobalKey<FormState>();
        return StatefulBuilder(
          builder: (context, setModalState) {
            final txProvider = Provider.of<TransactionProvider>(context);
            final user =
                Provider.of<AuthProvider>(context, listen: false).currentUser;
            final userId = user != null ? user['id'] as int : 0;

            void submitCategory() async {
              if (!categoryKey.currentState!.validate()) return;
              final name = _customCategoryController.text.trim();
              final key = name
                  .toLowerCase()
                  .replaceAll(RegExp(r'\s+'), '_')
                  .replaceAll(RegExp(r'[^a-z0-9_]'), '');

              final exists = txProvider.categories.any((c) => c['key'] == key);
              if (exists) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(L10n.tr(context, 'category_exists'))),
                );
                return;
              }

              final success = await txProvider.addCustomCategory(
                userId: userId,
                name: name,
                key: key,
                iconCode: selectedIcon.codePoint,
              );

              if (success && mounted) {
                _customCategoryController.clear();
                selectedIcon = Icons.stars;
                setModalState(() {});
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(L10n.tr(this.context, 'category_created')),
                  ),
                );
              }
            }

            void deleteCategory(int id) async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder:
                    (context) => AlertDialog(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      title: Text(
                        L10n.tr(context, 'delete_category_title'),
                        style: const TextStyle(color: Colors.white),
                      ),
                      content: Text(
                        L10n.tr(context, 'delete_category_confirm'),
                        style: const TextStyle(color: Color(0xFFCBD5E1)),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(
                            L10n.tr(context, 'cancel'),
                            style: const TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(
                            L10n.tr(context, 'delete'),
                            style: const TextStyle(color: Color(0xFFFF947A)),
                          ),
                        ),
                      ],
                    ),
              );

              if (confirmed == true) {
                final success = await txProvider.deleteCategory(id, userId);
                if (success) {
                  setModalState(() {});
                }
              }
            }

            return Dialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModalHeader(
                    L10n.tr(context, 'manage_categories'),
                    context,
                  ),
                  const SizedBox(height: 20),

                  // Category Creator Form
                  Form(
                    key: categoryKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel(L10n.tr(context, 'category_name')),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _customCategoryController,
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                            fontSize: 14,
                          ),
                          decoration: _buildInputDecoration(
                            L10n.tr(context, 'enter_category_name'),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return L10n.tr(context, 'required');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildLabel(L10n.tr(context, 'category_icon')),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 48,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: selectableIcons.length,
                            itemBuilder: (context, idx) {
                              final icon = selectableIcons[idx];
                              final isIconSelected = icon == selectedIcon;
                              return GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    selectedIcon = icon;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color:
                                        isIconSelected
                                            ? const Color(0xFFB8F4D2)
                                            : const Color(0xFF1E293B),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          isIconSelected
                                              ? const Color(0xFFB8F4D2)
                                              : const Color(0xFF334155),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    icon,
                                    color:
                                        isIconSelected
                                            ? const Color(0xFF162033)
                                            : const Color(0xFFCBD5E1),
                                    size: 18,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: submitCategory,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB8F4D2),
                              foregroundColor: const Color(0xFF162033),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              L10n.tr(context, 'create_custom_category'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // List
                  _buildLabel(L10n.tr(context, 'current_categories')),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: txProvider.categories.length,
                      separatorBuilder:
                          (_, __) => const Divider(
                            color: Color(0xFF1E293B),
                            height: 1,
                          ),
                      itemBuilder: (context, index) {
                        final cat = txProvider.categories[index];
                        final catId = cat['id'] as int;
                        final catName = cat['name'] as String;
                        final catKey = cat['key'] as String;

                        final isBuiltIn = [
                          'food_drinks',
                          'transportation',
                          'housing',
                          'bills_utilities',
                          'entertainment',
                          'shopping',
                          'health',
                          'education',
                          'travel',
                          'work',
                          'gifts',
                          'other',
                        ].contains(catKey);

                        final displayName =
                            isBuiltIn ? L10n.tr(context, catKey) : catName;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    IconData(
                                      // ignore: non_const_argument_for_const_parameter
                                      cat['icon_code'] as int,
                                      fontFamily: 'MaterialIcons',
                                    ),
                                    color: const Color(0xFF94A3B8),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    displayName,
                                    style: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              if (!isBuiltIn)
                                IconButton(
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFFF947A),
                                    size: 18,
                                  ),
                                  onPressed: () => deleteCategory(catId),
                                )
                              else
                                Text(
                                  L10n.tr(context, 'system_category'),
                                  style: const TextStyle(
                                    color: Color(0xFF475569),
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        );
      },
    );
  }

  void _showBackupModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final txProvider = Provider.of<TransactionProvider>(
          context,
          listen: false,
        );
        final user =
            Provider.of<AuthProvider>(context, listen: false).currentUser;
        final userId = user != null ? user['id'] as int : 0;

        void runExport() async {
          final backupData = await txProvider.exportBackup(userId);
          final jsonStr = const JsonEncoder.withIndent('  ').convert(backupData);
          final bytes = utf8.encode(jsonStr);

          try {
            String? savedPath;
            if (kIsWeb) {
              savedPath = await FilePicker.platform.saveFile(
                dialogTitle: 'Save Backup JSON',
                fileName: 'xarji_backup.json',
                bytes: bytes,
                type: FileType.custom,
                allowedExtensions: ['json'],
              );
            } else {
              final dir = await getApplicationDocumentsDirectory();
              savedPath = "${dir.path}/xarji_backup.json";
              final file = File(savedPath);
              await file.writeAsString(jsonStr);

              try {
                final userPickPath = await FilePicker.platform.saveFile(
                  dialogTitle: 'Save Backup JSON',
                  fileName: 'xarji_backup.json',
                  bytes: bytes,
                  type: FileType.custom,
                  allowedExtensions: ['json'],
                );
                if (userPickPath != null && userPickPath.isNotEmpty) {
                  savedPath = userPickPath;
                }
              } catch (_) {}
            }

            if (mounted) {
              Navigator.of(context).pop();
              showDialog(
                context: this.context,
                builder:
                    (context) => AlertDialog(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      title: Text(
                        L10n.tr(context, 'backup_saved'),
                        style: const TextStyle(color: Colors.white),
                      ),
                      content: Text(
                        "${L10n.tr(context, 'backup_saved_to')}\n${savedPath ?? 'xarji_backup.json'}",
                        style: const TextStyle(color: Color(0xFFCBD5E1)),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: jsonStr));
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  L10n.tr(this.context, 'copied_json_backup'),
                                ),
                              ),
                            );
                          },
                          child: Text(
                            L10n.tr(context, 'copy_json_instead'),
                            style: const TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            L10n.tr(context, 'ok'),
                            style: const TextStyle(color: Color(0xFFB8F4D2)),
                          ),
                        ),
                      ],
                    ),
              );
            }
          } catch (_) {
            await Clipboard.setData(ClipboardData(text: jsonStr));
            if (mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text(L10n.tr(this.context, 'copied_json_backup')),
                ),
              );
            }
          }
        }

        void runImport() async {
          _importJsonController.clear();

          Future<void> processImport(
            String jsonText,
            BuildContext dialogCtx,
          ) async {
            if (jsonText.trim().isEmpty) return;
            try {
              final parsed = jsonDecode(jsonText.trim());
              final success = await txProvider.importBackup(userId, parsed);
              if (dialogCtx.mounted) {
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? L10n.tr(this.context, 'database_restored')
                          : L10n.tr(this.context, 'import_failed'),
                    ),
                  ),
                );
              }
            } catch (_) {
              if (dialogCtx.mounted) {
                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                  SnackBar(content: Text(L10n.tr(dialogCtx, 'invalid_json'))),
                );
              }
            }
          }

          showDialog(
            context: context,
            builder:
                (dlgContext) => AlertDialog(
                  backgroundColor: Theme.of(dlgContext).colorScheme.surface,
                  title: Text(
                    L10n.tr(dlgContext, 'import_json'),
                    style: const TextStyle(color: Colors.white),
                  ),
                  content: SizedBox(
                    width: 380,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['json'],
                              withData: true,
                            );
                            if (result != null && result.files.isNotEmpty) {
                              final file = result.files.first;
                              String content = '';
                              if (file.bytes != null) {
                                content = utf8.decode(file.bytes!);
                              } else if (file.path != null) {
                                content = await File(file.path!).readAsString();
                              }
                              if (content.isNotEmpty && dlgContext.mounted) {
                                await processImport(content, dlgContext);
                              }
                            }
                          },
                          icon: const Icon(Icons.file_upload_outlined),
                          label: Text(
                            L10n.tr(dlgContext, 'upload_json_file'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Expanded(child: Divider(color: Color(0xFF334155))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                "OR PASTE RAW JSON",
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Color(0xFF334155))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _importJsonController,
                          maxLines: 4,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                          decoration: InputDecoration(
                            hintText:
                                '{ "expenses": [...], "income": [...], "categories": [...] }',
                            hintStyle: const TextStyle(
                              color: Color(0xFF475569),
                            ),
                            filled: true,
                            fillColor: const Color(0xFF0D1321),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: Color(0xFF334155),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: Color(0xFFB8F4D2),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dlgContext).pop(),
                      child: Text(
                        L10n.tr(dlgContext, 'cancel'),
                        style: const TextStyle(color: Color(0xFF94A3B8)),
                      ),
                    ),
                    TextButton(
                      onPressed:
                          () => processImport(
                            _importJsonController.text,
                            dlgContext,
                          ),
                      child: Text(
                        L10n.tr(dlgContext, 'import'),
                        style: const TextStyle(
                          color: Color(0xFFB8F4D2),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildModalHeader(L10n.tr(context, 'backup_migration'), context),
              const SizedBox(height: 12),
              Text(
                L10n.tr(context, 'backup_description'),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: runExport,
                      icon: const Icon(Icons.download, size: 16),
                      label: Text(L10n.tr(context, 'export_json')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB8F4D2),
                        side: const BorderSide(color: Color(0xFFB8F4D2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: runImport,
                      icon: const Icon(Icons.upload, size: 16),
                      label: Text(L10n.tr(context, 'import_json')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFF947A),
                        side: const BorderSide(color: Color(0xFFFF947A)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _showPasscodeModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final lockProvider = Provider.of<LockProvider>(context);
        final user =
            Provider.of<AuthProvider>(context, listen: false).currentUser;
        final userId = user != null ? user['id'] as int : 0;

        final passcodeController = TextEditingController();

        void setLock() async {
          final code = passcodeController.text.trim();
          if (code.length != 6 || int.tryParse(code) == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(L10n.tr(context, 'passcode_min_length'))),
            );
            return;
          }
          final success = await lockProvider.setLock(userId, code);
          if (context.mounted) Navigator.of(context).pop();
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(L10n.tr(context, 'passcode_enabled_success')),
              ),
            );
          }
        }

        void removeLock() async {
          final code = passcodeController.text.trim();
          if (code.length != 6 || int.tryParse(code) == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  L10n.tr(context, 'enter_current_passcode_prompt'),
                ),
              ),
            );
            return;
          }
          final success = await lockProvider.disableLock(userId, code);
          if (success) {
            if (context.mounted) Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(L10n.tr(context, 'passcode_disabled_success')),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(L10n.tr(context, 'incorrect_passcode'))),
            );
          }
        }

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildModalHeader(
                L10n.tr(context, 'passcode_protection'),
                context,
              ),
              const SizedBox(height: 12),
              Text(
                lockProvider.lockEnabled
                    ? L10n.tr(context, 'passcode_enabled_desc')
                    : L10n.tr(context, 'passcode_disabled_desc'),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 20),
              if (lockProvider.lockEnabled) ...[
                _buildLabel(L10n.tr(context, 'current_passcode')),
                const SizedBox(height: 8),
                TextField(
                  controller: passcodeController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 14,
                  ),
                  decoration: _buildInputDecoration(
                    L10n.tr(context, 'enter_current_passcode_hint'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: removeLock,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF947A),
                      foregroundColor: const Color(0xFF162033),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      L10n.tr(context, 'disable_passcode_lock_btn'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else ...[
                _buildLabel(L10n.tr(context, 'new_passcode')),
                const SizedBox(height: 8),
                TextField(
                  controller: passcodeController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 14,
                  ),
                  decoration: _buildInputDecoration(
                    L10n.tr(context, 'enter_new_passcode_hint'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: setLock,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB8F4D2),
                      foregroundColor: const Color(0xFF162033),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      L10n.tr(context, 'enable_passcode_lock_btn'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.surface,
            title: Text(
              L10n.tr(context, 'clear_data_title'),
              style: const TextStyle(color: Colors.white),
            ),
            content: Text(
              L10n.tr(context, 'clear_data_confirm'),
              style: const TextStyle(color: Color(0xFFCBD5E1)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  L10n.tr(context, 'cancel'),
                  style: const TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  L10n.tr(context, 'delete_everything'),
                  style: const TextStyle(color: Color(0xFFFF947A)),
                ),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user == null) return;
      final userId = user['id'] as int;

      final db = DatabaseHelper.instance;
      final sqldb = await db.database;

      await sqldb.delete('expenses', where: 'user_id = ?', whereArgs: [userId]);
      await sqldb.delete('income', where: 'user_id = ?', whereArgs: [userId]);
      await sqldb.delete(
        'categories',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await sqldb.delete('locks', where: 'user_id = ?', whereArgs: [userId]);

      if (mounted) {
        Provider.of<TransactionProvider>(
          context,
          listen: false,
        ).fetchAll(userId);
        Provider.of<LockProvider>(context, listen: false).init(userId);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.tr(context, 'records_cleared'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark =
        settingsProvider.themeMode == ThemeMode.dark ||
        (settingsProvider.themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.tr(context, 'personal_spending'),
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              L10n.tr(context, 'settings'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF111A2B),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section: Profile & Security
            _buildSectionHeader(L10n.tr(context, 'account_security')),
            const SizedBox(height: 8),
            _buildSettingsCard(
              children: [
                _buildSettingsTile(
                  icon: Icons.person_outline,
                  title: L10n.tr(context, 'account_profile'),
                  subtitle: L10n.tr(context, 'profile_settings_sub'),
                  onTap: () => _showProfileModal(context),
                  context: context,
                ),
                const Divider(color: Color(0xFF1E293B), height: 1, indent: 48),
                _buildSettingsTile(
                  icon: Icons.key_outlined,
                  title: L10n.tr(context, 'change_password'),
                  subtitle: L10n.tr(context, 'change_password_sub'),
                  onTap: () => _showChangePasswordModal(context),
                  context: context,
                ),
                const Divider(color: Color(0xFF1E293B), height: 1, indent: 48),
                _buildSettingsTile(
                  icon: Icons.lock_outline,
                  title: L10n.tr(context, 'passcode_protection'),
                  subtitle: L10n.tr(context, 'passcode_protection_sub'),
                  onTap: () => _showPasscodeModal(context),
                  context: context,
                ),
              ],
              context: context,
            ),

            const SizedBox(height: 20),

            // Section: Customization
            _buildSectionHeader(L10n.tr(context, 'app_customization')),
            const SizedBox(height: 8),
            _buildSettingsCard(
              children: [
                _buildSettingsTile(
                  icon: Icons.language_outlined,
                  title: L10n.tr(context, 'language'),
                  subtitle: settingsProvider.language == 'ku'
                      ? 'کوردی (سۆرانی)'
                      : 'English',
                  onTap: () => _showLanguageModal(context),
                  context: context,
                ),
                const Divider(color: Color(0xFF1E293B), height: 1, indent: 48),
                _buildSettingsTile(
                  icon: Icons.tune_outlined,
                  title: L10n.tr(context, 'preferences'),
                  subtitle: L10n.tr(context, 'preferences_sub'),
                  onTap: () => _showPreferencesModal(context),
                  context: context,
                ),
                const Divider(color: Color(0xFF1E293B), height: 1, indent: 48),
                _buildSettingsTile(
                  icon: Icons.category_outlined,
                  title: L10n.tr(context, 'category_manager'),
                  subtitle: L10n.tr(context, 'category_manager_sub'),
                  onTap: () => _showCategoryManagerModal(context),
                  context: context,
                ),
              ],
              context: context,
            ),

            const SizedBox(height: 20),

            // Section: Data Control
            _buildSectionHeader(L10n.tr(context, 'data_storage')),
            const SizedBox(height: 8),
            _buildSettingsCard(
              children: [
                _buildSettingsTile(
                  icon: Icons.backup_outlined,
                  title: L10n.tr(context, 'export_backup'),
                  subtitle: L10n.tr(context, 'backup_restore_sub'),
                  onTap: () => _showBackupModal(context),
                  context: context,
                ),
              ],
              context: context,
            ),

            const SizedBox(height: 20),

            // Section: Danger Zone
            _buildSectionHeader(L10n.tr(context, 'clear_database')),
            const SizedBox(height: 8),
            _buildSettingsCard(
              color: const Color(0x10FF947A),
              children: [
                _buildSettingsTile(
                  icon: Icons.delete_forever_outlined,
                  title: L10n.tr(context, 'clear_database'),
                  subtitle: L10n.tr(context, 'clear_database_sub'),
                  color: const Color(0xFFFF947A),
                  onTap: _clearAllData,
                  context: context,
                ),
              ],
              context: context,
            ),

            const SizedBox(height: 16),

            // App Version & Developer Footer (English)
            Center(
              child: Column(
                children: const [
                  Text(
                    'Version 1.00',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Developed by Rebwar from Kurdan dev',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required List<Widget> children,
    required BuildContext context,
    Color? color,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color:
              color ??
              Theme.of(context).cardTheme.color ??
              const Color(0xFF1E293B),
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required BuildContext context,
    Color? color,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? const Color(0xFFB8F4D2), size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Color(0xFF475569),
        size: 18,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    );
  }

  Widget _buildModalHeader(String title, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          constraints: const BoxConstraints(),
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFCBD5E1),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF475569), fontSize: 13),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB8F4D2)),
      ),
      filled: true,
      fillColor: const Color(0xFF0D1321),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
