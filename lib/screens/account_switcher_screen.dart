import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';
import '../providers/preferences_provider.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class AccountSwitcherScreen extends ConsumerStatefulWidget {
  const AccountSwitcherScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AccountSwitcherScreen> createState() => _AccountSwitcherScreenState();
}

class _AccountSwitcherScreenState extends ConsumerState<AccountSwitcherScreen> {
  final PreferencesService _prefsService = PreferencesService();
  final AuthService _authService = AuthService();
  List<Map<String, String>> _savedAccounts = [];
  bool _isLoading = true;
  String? _currentUserEmail;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
    _currentUserEmail = FirebaseAuth.instance.currentUser?.email;
  }

  Future<void> _loadAccounts() async {
    final accounts = await _prefsService.getSavedAccounts();
    setState(() {
      _savedAccounts = accounts;
      _isLoading = false;
    });
  }

  Future<void> _switchAccount(String email) async {
    final theme = ref.read(themeProvider);
    final isDark = theme == 'Dark';

    // Show password dialog
    final password = await _showPasswordDialog(email, isDark);

    if (password == null) return;

    setState(() => _isLoading = true);

    try {
      // Sign out current user
      await _authService.signOut();

      // Sign in with selected account
      final result = await _authService.signIn(
        email: email,
        password: password,
      );

      if (result.success) {
        if (mounted) {
          // Save account if not already saved
          await _prefsService.saveAccount(
            email,
            result.user?.displayName ?? 'User',
          );

          // Pop to root - AuthWrapper will show Preferences for new user
          Navigator.of(context).popUntil((route) => route.isFirst);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Switched to $email'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.errorMessage ?? 'Failed to switch account'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<String?> _showPasswordDialog(String email, bool isDark) async {
    final passwordController = TextEditingController();
    bool obscurePassword = true;

    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          title: Text(
            'Enter Password',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Signing in as:',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                autofocus: true,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Password',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                  prefixIcon: Icon(
                    Icons.lock_outline,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onPressed: () {
                      setDialogState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF1A1A1A) : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark ? Colors.teal : Colors.blue,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, passwordController.text);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? Colors.teal : Colors.blue,
              ),
              child: const Text('Sign In'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeAccount(String email, bool isDark) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        title: Text(
          'Remove Account',
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        content: Text(
          'Remove $email from quick access?\n\nYou can still sign in manually.',
          style: TextStyle(color: isDark ? Colors.grey[300] : Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _prefsService.removeAccount(email);
      await _loadAccounts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account removed from quick access'),
          ),
        );
      }
    }
  }

  Future<void> _handleAddAccount() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final isDark = theme == 'Dark';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.blue[700],
        foregroundColor: Colors.white,
        title: const Text('Switch Account'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savedAccounts.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 80,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No saved accounts',
              style: TextStyle(
                fontSize: 18,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to save accounts for quick access',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[600] : Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _handleAddAccount,
              icon: const Icon(Icons.add),
              label: const Text('Add Account'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF4B5563) : Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current account section
          if (_currentUserEmail != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Current Account',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey[500] : Colors.grey[600],
                ),
              ),
            ),
            _AccountCard(
              email: _currentUserEmail!,
              name: FirebaseAuth.instance.currentUser?.displayName ?? 'User',
              isCurrent: true,
              isDark: isDark,
              onTap: null,
              onRemove: null,
            ),
            const SizedBox(height: 24),
          ],

          // Saved accounts section
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Saved Accounts',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[500] : Colors.grey[600],
              ),
            ),
          ),
          ..._savedAccounts
              .where((acc) => acc['email'] != _currentUserEmail)
              .map((account) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AccountCard(
                email: account['email']!,
                name: account['name']!,
                isCurrent: false,
                isDark: isDark,
                onTap: () => _switchAccount(account['email']!),
                onRemove: () => _removeAccount(account['email']!, isDark),
              ),
            );
          }).toList(),

          const SizedBox(height: 16),

          // Add another account button
          OutlinedButton.icon(
            onPressed: _handleAddAccount,
            icon: const Icon(Icons.add),
            label: const Text('Add Another Account'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? Colors.teal : Colors.blue,
              side: BorderSide(
                color: isDark ? Colors.teal : Colors.blue,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String email;
  final String name;
  final bool isCurrent;
  final bool isDark;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const _AccountCard({
    required this.email,
    required this.name,
    required this.isCurrent,
    required this.isDark,
    this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isCurrent
          ? (isDark ? const Color(0xFF374151) : Colors.blue[50])
          : (isDark ? const Color(0xFF2A2A2A) : Colors.white),
      child: InkWell(
        onTap: isCurrent ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isCurrent
                    ? (isDark ? Colors.teal : Colors.blue)
                    : (isDark ? const Color(0xFF4B5563) : Colors.grey[300]),
                radius: 24,
                child: Text(
                  name[0].toUpperCase(),
                  style: TextStyle(
                    color: isCurrent ? Colors.white : (isDark ? Colors.white : Colors.black87),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.teal.withOpacity(0.2)
                              : Colors.blue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Current',
                          style: TextStyle(
                            color: isDark ? Colors.teal : Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isCurrent) ...[
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    size: 20,
                  ),
                  onPressed: onRemove,
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}