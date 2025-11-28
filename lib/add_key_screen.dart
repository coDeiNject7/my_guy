import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'database_helper.dart';
import 'theme/app_theme.dart';
import 'widgets/gradient_widgets.dart';
import 'password_management_screen.dart';

class AddKeyScreen extends StatefulWidget {
  const AddKeyScreen({super.key});

  @override
  _AddKeyScreenState createState() => _AddKeyScreenState();
}

class _AddKeyScreenState extends State<AddKeyScreen> {
  final _openaiKeyController = TextEditingController();
  final _openrouterKeyController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  String? _currentOpenAIKey;
  String? _currentOpenRouterKey;
  List<Map<String, dynamic>> _allKeys = [];
  DateTime? _rateLimitResetTime;
  Timer? _rateLimitTimer;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadKeys();
    _startRateLimitTimer();
  }

  @override
  void dispose() {
    _rateLimitTimer?.cancel();
    _openaiKeyController.dispose();
    _openrouterKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadKeys() async {
    _allKeys = await _dbHelper.getAllKeys();
    _currentOpenAIKey = await _dbHelper.getCurrentKey();
    _currentOpenRouterKey = await _dbHelper.getOpenRouterKey();
    
    // Load rate limit reset time
    final rateLimitData = await _dbHelper.getRateLimitResetTime();
    if (rateLimitData != null && rateLimitData.isNotEmpty) {
      final resetTimeStr = rateLimitData['reset_time'];
      if (resetTimeStr != null) {
        try {
          // Try parsing as milliseconds timestamp first
          final milliseconds = int.tryParse(resetTimeStr);
          if (milliseconds != null) {
            _rateLimitResetTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
          } else {
            // Fall back to ISO format parsing
            _rateLimitResetTime = DateTime.parse(resetTimeStr);
          }
        } catch (e) {
          print('Error parsing rate limit reset time: $e');
        }
      }
    }
    
    setState(() {});
  }

  void _startRateLimitTimer() {
    _rateLimitTimer?.cancel();
    _rateLimitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_rateLimitResetTime != null) {
        final now = DateTime.now();
        if (now.isBefore(_rateLimitResetTime!)) {
          setState(() {
            _remainingTime = _rateLimitResetTime!.difference(now);
          });
        } else {
          setState(() {
            _remainingTime = Duration.zero;
            _rateLimitResetTime = null;
          });
          timer.cancel();
        }
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  Future<void> _saveOpenAIKey() async {
    final key = _openaiKeyController.text.trim();
    if (key.isEmpty) return;

    // Check if key already exists
    var existingKey = _allKeys.firstWhere((k) => k['key_value'] == key, orElse: () => <String, dynamic>{});
    if (existingKey.isNotEmpty) {
      // Set as current
      await _dbHelper.setCurrentKey(existingKey['id']);
    } else {
      // Insert new key
      await _dbHelper.insertKey(key, true);
    }

    setState(() {
      _openaiKeyController.clear();
    });

    _loadKeys();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('OpenAI API key saved!'),
          backgroundColor: AppColors.accentPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _saveOpenRouterKey() async {
    final key = _openrouterKeyController.text.trim();
    if (key.isEmpty) return;

    await _dbHelper.saveOpenRouterKey(key);

    setState(() {
      _openrouterKeyController.clear();
    });

    _loadKeys();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('OpenRouter API key saved!'),
          backgroundColor: AppColors.accentPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _launchOpenRouterApiKeysPage() async {
    final Uri url = Uri.parse('https://openrouter.ai/settings/keys');
    await _launchUrl(url, 'OpenRouter');
  }

  Future<void> _launchOpenAIApiKeysPage() async {
    final Uri url = Uri.parse('https://platform.openai.com/api-keys');
    await _launchUrl(url, 'OpenAI');
  }

  Future<void> _launchUrl(Uri url, String provider) async {
    print('Attempting to open URL: $url');
    
    try {
      // Try multiple launch modes for better compatibility
      bool launched = false;
      
      // First try: external application
      try {
        launched = await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
        print('External application launch result: $launched');
      } catch (e) {
        print('External application launch failed: $e');
      }
      
      // Second try: platform default if first failed
      if (!launched) {
        try {
          launched = await launchUrl(
            url,
            mode: LaunchMode.platformDefault,
          );
          print('Platform default launch result: $launched');
        } catch (e) {
          print('Platform default launch failed: $e');
        }
      }
      
      // Third try: in-app web view if others failed
      if (!launched) {
        try {
          launched = await launchUrl(
            url,
            mode: LaunchMode.inAppWebView,
          );
          print('In-app web view launch result: $launched');
        } catch (e) {
          print('In-app web view launch failed: $e');
        }
      }
      
      if (launched) {
        print('Successfully opened browser');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening $provider API Keys page...'),
              backgroundColor: AppColors.accentPrimary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        print('All launch attempts failed');
        // Fallback: show URL in a snackbar with copy option
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Could not open browser automatically'),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: url.toString()));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('URL copied to clipboard!')),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Tap to copy: ${url.toString()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: AppColors.accentOrange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 8),
            ),
          );
        }
      }
    } catch (e) {
      print('Unexpected error: $e');
      // Handle unexpected error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e\nTap to copy URL'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            action: SnackBarAction(
              label: 'Copy URL',
              textColor: Colors.white,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url.toString()));
              },
            ),
            duration: const Duration(seconds: 6),
          ),
        );
      }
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
                  icon: Icons.vpn_key,
                  animate: false,
                  color: AppColors.accentGold,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'API Keys',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const GlowingIcon(
                  icon: Icons.lock,
                  animate: false,
                  color: AppColors.accentGold,
                  size: 24,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PasswordManagementScreen(),
                    ),
                  );
                },
                tooltip: 'Password Management',
              ),
            ],
          ),
        ),
      ),
      body: GradientBackground(
        gradient: AppColors.primaryGradient,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Rate limit warning (if active)
                  if (_rateLimitResetTime != null && _remainingTime.inSeconds > 0)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.accentOrange.withOpacity(0.2),
                            AppColors.accentOrange.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.accentOrange,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.accentOrange,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rate Limit Active',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.accentOrange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Resets in: ${_formatDuration(_remainingTime)}',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // OpenAI Key Section
                  GradientCard(
                  gradient: AppColors.cardGradient,
                  showShimmer: true,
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
                              Icons.vpn_key,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'OpenAI API Key',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentPrimary.withOpacity(0.1),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _openaiKeyController,
                          maxLines: 3,
                          style: Theme.of(context).textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'sk-proj-...',
                            hintStyle: TextStyle(
                              color: AppColors.textHint,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(
                              Icons.key,
                              color: AppColors.accentGold.withOpacity(0.7),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.accentPrimary.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.accentPrimary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: AppColors.primaryMedium.withOpacity(0.5),
                            contentPadding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Get Token button
                      GradientButton(
                        text: 'Get API Key from OpenAI',
                        icon: Icons.launch,
                        onPressed: _launchOpenAIApiKeysPage,
                        width: double.infinity,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.accentSecondary,
                            AppColors.accentPrimary,
                          ],
                        ),
                        showShimmer: false,
                      ),
                      const SizedBox(height: 8),
                      // Help text
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.accentSecondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.accentSecondary.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppColors.accentSecondary,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tap above to visit OpenAI\'s website and create your API key',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.accentSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: GradientButton(
                          text: 'Save OpenAI Key',
                          icon: Icons.save,
                          onPressed: _saveOpenAIKey,
                          gradient: AppColors.accentGradient,
                          showShimmer: true,
                        ),
                      ),
                    ],
                  ),
                  ),
                  const SizedBox(height: 24),

                  // OpenRouter Key Section
                  GradientCard(
                    gradient: AppColors.cardGradient,
                    showShimmer: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.accentSecondary,
                                    AppColors.accentPrimary,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.router,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'OpenRouter API Key',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          decoration: BoxDecoration(
                            gradient: AppColors.cardGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentSecondary.withOpacity(0.1),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _openrouterKeyController,
                            maxLines: 3,
                            style: Theme.of(context).textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: 'sk-or-v1-...',
                              hintStyle: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.router,
                                color: AppColors.accentSecondary.withOpacity(0.7),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.accentSecondary.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.accentSecondary,
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: AppColors.primaryMedium.withOpacity(0.5),
                              contentPadding: const EdgeInsets.all(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Get Token button
                        GradientButton(
                          text: 'Get API Key from OpenRouter',
                          icon: Icons.launch,
                          onPressed: _launchOpenRouterApiKeysPage,
                          width: double.infinity,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.accentSecondary,
                              AppColors.accentPrimary,
                            ],
                          ),
                          showShimmer: false,
                        ),
                        const SizedBox(height: 8),
                        // Help text
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.accentSecondary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.accentSecondary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.accentSecondary,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Required for using OpenRouter models (Mistral, DeepSeek, etc.)',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.accentSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: GradientButton(
                            text: 'Save OpenRouter Key',
                            icon: Icons.save,
                            onPressed: _saveOpenRouterKey,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.accentSecondary,
                                AppColors.accentPrimary,
                              ],
                            ),
                            showShimmer: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Current keys section
                  GradientCard(
                    gradient: (_currentOpenAIKey != null || _currentOpenRouterKey != null)
                        ? AppColors.goldGradient 
                        : AppColors.cardGradient,
                    showShimmer: (_currentOpenAIKey != null || _currentOpenRouterKey != null),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GlowingIcon(
                              icon: Icons.star,
                              animate: (_currentOpenAIKey != null || _currentOpenRouterKey != null),
                              color: (_currentOpenAIKey != null || _currentOpenRouterKey != null)
                                  ? AppColors.accentGold 
                                  : AppColors.textSecondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Active API Keys',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: (_currentOpenAIKey != null || _currentOpenRouterKey != null)
                                    ? AppColors.accentGold 
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // OpenAI Key Status
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: _currentOpenAIKey != null
                                ? AppColors.cardGradient
                                : LinearGradient(
                                    colors: [
                                      AppColors.primaryMedium.withOpacity(0.3),
                                      AppColors.primaryLight.withOpacity(0.3),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _currentOpenAIKey != null 
                                  ? AppColors.accentPrimary.withOpacity(0.5)
                                  : AppColors.textSecondary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _currentOpenAIKey != null ? Icons.check_circle : Icons.warning,
                                color: _currentOpenAIKey != null 
                                    ? AppColors.accentPrimary 
                                    : AppColors.textSecondary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OpenAI',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      _currentOpenAIKey != null 
                                          ? '${_currentOpenAIKey!.substring(0, 12)}...${_currentOpenAIKey!.substring(_currentOpenAIKey!.length - 4)}'
                                          : 'No key configured',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontFamily: 'monospace',
                                        color: _currentOpenAIKey != null 
                                            ? AppColors.textPrimary 
                                            : AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_currentOpenAIKey != null)
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: _currentOpenAIKey!));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('OpenAI key copied!'),
                                        backgroundColor: AppColors.accentPrimary,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentPrimary.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.copy,
                                      size: 16,
                                      color: AppColors.accentPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // OpenRouter Key Status
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: _currentOpenRouterKey != null
                                ? AppColors.cardGradient
                                : LinearGradient(
                                    colors: [
                                      AppColors.primaryMedium.withOpacity(0.3),
                                      AppColors.primaryLight.withOpacity(0.3),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _currentOpenRouterKey != null 
                                  ? AppColors.accentSecondary.withOpacity(0.5)
                                  : AppColors.textSecondary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _currentOpenRouterKey != null ? Icons.check_circle : Icons.warning,
                                color: _currentOpenRouterKey != null 
                                    ? AppColors.accentSecondary 
                                    : AppColors.textSecondary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OpenRouter',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      _currentOpenRouterKey != null 
                                          ? '${_currentOpenRouterKey!.substring(0, 12)}...${_currentOpenRouterKey!.substring(_currentOpenRouterKey!.length - 4)}'
                                          : 'No key configured',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontFamily: 'monospace',
                                        color: _currentOpenRouterKey != null 
                                            ? AppColors.textPrimary 
                                            : AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_currentOpenRouterKey != null)
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: _currentOpenRouterKey!));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('OpenRouter key copied!'),
                                        backgroundColor: AppColors.accentSecondary,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentSecondary.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.copy,
                                      size: 16,
                                      color: AppColors.accentSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Key history section header
                  Row(
                    children: [
                      const GlowingIcon(
                        icon: Icons.history,
                        animate: false,
                        color: AppColors.accentSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'OpenAI Key History',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_allKeys.length} keys',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.accentGold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Key history list
                  SizedBox(
                    height: 300,
                    child: _allKeys.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.key_off,
                                size: 24,
                                color: AppColors.textSecondary.withOpacity(0.5),
                              ),
                              Text(
                                'No API keys saved',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _allKeys.length,
                          itemBuilder: (context, index) {
                            final key = _allKeys[index];
                            final isCurrent = key['is_current'] == 1;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: GradientCard(
                                gradient: isCurrent 
                                    ? AppColors.goldGradient 
                                    : AppColors.cardGradient,
                                showShimmer: isCurrent,
                                onTap: () {
                                  _openaiKeyController.text = key['key_value'];
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Key copied to input field!'),
                                      backgroundColor: AppColors.accentPrimary,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                },
                                child: ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: isCurrent 
                                            ? AppColors.accentGradient
                                            : AppColors.cardGradient,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isCurrent ? Icons.star : Icons.key,
                                        size: 16,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    '${key['key_value'].substring(0, 12)}...${key['key_value'].substring(key['key_value'].length - 4)}',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontFamily: 'monospace',
                                      fontWeight: isCurrent 
                                          ? FontWeight.bold 
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  subtitle: Text(
                                    isCurrent ? 'Currently Active' : 'Tap to use',
                                    style: TextStyle(
                                      color: isCurrent 
                                          ? AppColors.accentGold 
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: isCurrent 
                                          ? FontWeight.bold 
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isCurrent)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: AppColors.accentGradient,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            'ACTIVE',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppColors.textPrimary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )
                                      else
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                            },
                          ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
