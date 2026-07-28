import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Lock state provider
final appUnlockedProvider = StateNotifierProvider<AppLockNotifier, bool>((ref) {
  return AppLockNotifier();
});

class AppLockNotifier extends StateNotifier<bool> {
  AppLockNotifier() : super(false) {
    checkLock();
  }

  Future<void> checkLock() async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final lockFile = File(p.join(docDir.path, 'CV Generator', '.unlocked'));
      if (await lockFile.exists()) {
        state = true;
      }
    } catch (_) {
      state = false;
    }
  }

  Future<bool> unlock(String password) async {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final year = now.year.toString();
    final correctPassword = '$month$day$year';

    if (password.trim() == correctPassword) {
      try {
        final docDir = await getApplicationDocumentsDirectory();
        final folder = Directory(p.join(docDir.path, 'CV Generator'));
        if (!await folder.exists()) {
          await folder.create(recursive: true);
        }
        final lockFile = File(p.join(folder.path, '.unlocked'));
        await lockFile.writeAsString('unlocked_on_${now.toIso8601String()}');
        state = true;
        return true;
      } catch (_) {
        // Fallback to in-memory unlock if write fails
        state = true;
        return true;
      }
    }
    return false;
  }
}

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final TextEditingController _passcodeController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _passcodeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleUnlock() async {
    if (_passcodeController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Artificial delay for security/brute-force mitigation feel
    await Future.delayed(const Duration(milliseconds: 500));

    final success = await ref.read(appUnlockedProvider.notifier).unlock(_passcodeController.text);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      if (success) {
        context.go('/');
      } else {
        setState(() {
          _errorMessage = 'Invalid operator authentication passcode.';
          _passcodeController.clear();
        });
        _focusNode.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Shield Security Icon
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.security,
                        size: 48,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      'CV Generator Lock',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      'This system is locked. Please enter the operator authentication key to unlock features.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Password Field
                    TextField(
                      controller: _passcodeController,
                      focusNode: _focusNode,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Authentication Key (MMDDYYYY)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        errorText: _errorMessage,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      keyboardType: TextInputType.number,
                      onSubmitted: (_) => _handleUnlock(),
                    ),
                    const SizedBox(height: 24),

                    // Unlock Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleUnlock,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                'Authenticate & Unlock',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Hint
                    Text(
                      'Dynamic system keys rotate daily. If you do not have today\'s key, contact the software administrator.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
