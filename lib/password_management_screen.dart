import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'theme/app_theme.dart';
import 'widgets/gradient_widgets.dart';

class PasswordManagementScreen extends StatefulWidget {
  const PasswordManagementScreen({super.key});

  @override
  _PasswordManagementScreenState createState() => _PasswordManagementScreenState();
}

class _PasswordManagementScreenState extends State<PasswordManagementScreen> {
  final _masterPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  bool _hasMasterPassword = false;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkMasterPassword();
  }

  @override
  void dispose() {
    _masterPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _checkMasterPassword() async {
    final password = await _dbHelper.getMasterPassword();
    setState(() {
      _hasMasterPassword = password != null;
    });
  }

  Future<void> _setMasterPassword() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword.isEmpty) {
      _showMessage('Please enter a password', isError: true);
      return;
    }

    if (newPassword != confirmPassword) {
      _showMessage('Passwords do not match', isError: true);
      return;
    }

    if (newPassword.length < 6) {
      _showMessage('Password must be at least 6 characters', isError: true);
      return;
    }

    await _dbHelper.setMasterPassword(newPassword);
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    
    setState(() {
      _hasMasterPassword = true;
      _isAuthenticated = true;
    });

    _showMessage('Master password set successfully!');
  }

  Future<void> _verifyMasterPassword() async {
    final inputPassword = _masterPasswordController.text.trim();
    final storedPassword = await _dbHelper.getMasterPassword();

    if (inputPassword == storedPassword) {
      setState(() {
        _isAuthenticated = true;
      });
      _masterPasswordController.clear();
      _showMessage('Authentication successful!');
    } else {
      _showMessage('Incorrect password', isError: true);
    }
  }

  Future<void> _resetMasterPassword() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMedium,
        title: Text(
          'Reset Master Password',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.accentOrange,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'This will remove all folder and session passwords. Continue?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _dbHelper.resetMasterPassword();
              setState(() {
                _hasMasterPassword = false;
                _isAuthenticated = false;
              });
              _showMessage('Master password reset successfully');
            },
            child: const Text('Reset', style: TextStyle(color: AppColors.accentOrange)),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : AppColors.accentPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const GlowingIcon(
                icon: Icons.arrow_back,
                animate: false,
                size: 26,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlowingIcon(
                  icon: Icons.lock,
                  animate: false,
                  color: AppColors.accentGold,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Password Management',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            centerTitle: true,
          ),
        ),
      ),
      body: GradientBackground(
        gradient: AppColors.primaryGradient,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Info Card
                GradientCard(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accentSecondary.withValues(alpha: 0.2),
                      AppColors.accentPrimary.withValues(alpha: 0.1),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.accentSecondary,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Master password protects all your folder and session locks',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Set or Verify Master Password
                if (!_hasMasterPassword) ...[
                  // Set New Master Password
                  GradientCard(
                    gradient: AppColors.cardGradient,
                    showShimmer: true,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.add_moderator,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Create Master Password',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _newPasswordController,
                            obscureText: true,
                            style: Theme.of(context).textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: 'Enter new password',
                              hintStyle: TextStyle(color: AppColors.textHint),
                              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.accentGold),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: AppColors.primaryMedium.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmPasswordController,
                            obscureText: true,
                            style: Theme.of(context).textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: 'Confirm password',
                              hintStyle: TextStyle(color: AppColors.textHint),
                              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.accentGold),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: AppColors.primaryMedium.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: GradientButton(
                              text: 'Set Master Password',
                              icon: Icons.save,
                              onPressed: _setMasterPassword,
                              gradient: AppColors.accentGradient,
                              showShimmer: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (!_isAuthenticated) ...[
                  // Verify Master Password
                  GradientCard(
                    gradient: AppColors.cardGradient,
                    showShimmer: true,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.verified_user,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Enter Master Password',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _masterPasswordController,
                            obscureText: true,
                            style: Theme.of(context).textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: 'Master password',
                              hintStyle: TextStyle(color: AppColors.textHint),
                              prefixIcon: const Icon(Icons.password, color: AppColors.accentGold),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: AppColors.primaryMedium.withValues(alpha: 0.5),
                            ),
                            onSubmitted: (_) => _verifyMasterPassword(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: GradientButton(
                                  text: 'Verify',
                                  icon: Icons.check,
                                  onPressed: _verifyMasterPassword,
                                  gradient: AppColors.goldGradient,
                                  showShimmer: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GradientButton(
                                  text: 'Reset',
                                  icon: Icons.refresh,
                                  onPressed: _resetMasterPassword,
                                  gradient: LinearGradient(
                                    colors: [AppColors.accentOrange, Colors.red],
                                  ),
                                  showShimmer: false,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // Authenticated - Show Options
                  GradientCard(
                    gradient: AppColors.goldGradient,
                    showShimmer: true,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.accentGold,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Authenticated',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentGold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'You can now lock/unlock folders and sessions',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          GradientButton(
                            text: 'Change Master Password',
                            icon: Icons.edit,
                            onPressed: () {
                              setState(() {
                                _hasMasterPassword = false;
                                _isAuthenticated = false;
                              });
                            },
                            gradient: LinearGradient(
                              colors: [AppColors.accentSecondary, AppColors.accentPrimary],
                            ),
                            showShimmer: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Instructions Card
                GradientCard(
                  gradient: AppColors.cardGradient,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              color: AppColors.accentGold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'How to Use',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildInstructionItem('1. Set a master password to enable locking'),
                        _buildInstructionItem('2. Lock folders/sessions from their menus'),
                        _buildInstructionItem('3. Enter individual passwords for each lock'),
                        _buildInstructionItem('4. Use master password to reset if forgotten'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.arrow_right,
            color: AppColors.accentSecondary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
