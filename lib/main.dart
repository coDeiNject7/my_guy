import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'openai_service.dart';
import 'add_key_screen.dart';
import 'used_tokens_screen.dart';
import 'database_helper.dart';
import 'theme/app_theme.dart';
import 'widgets/gradient_widgets.dart';
import 'services/ai_service.dart';
import 'services/voice_service.dart';
import 'widgets/voice_animation.dart';
import 'widgets/reasoning_widget.dart';

void main() {
  // Initialize sqflite for desktop platforms
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // Initialize FFI
    sqfliteFfiInit();
    // Change the default factory
    databaseFactory = databaseFactoryFfi;
  }
  
  runApp(const SplashApp());
}

class SplashApp extends StatelessWidget {
  const SplashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyGuy AI Chat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Scale animation for logo
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    // Fade animation for text
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // Pulse animation for glow effect
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start animations
    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      _fadeController.forward();
      _pulseController.repeat(reverse: true);
    });

    // Navigate to main app after delay
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const MyApp(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        gradient: AppColors.primaryGradient,
        showStars: true,
        animationType: AnimationType.splash,
        showAnimatedParticles: true,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated logo with glow effect
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentGold.withOpacity(_pulseAnimation.value * 0.6),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                        BoxShadow(
                          color: AppColors.accentPrimary.withOpacity(_pulseAnimation.value * 0.4),
                          blurRadius: 60,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accentGold,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.smart_toy,
                                size: 60,
                                color: AppColors.textPrimary,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 40),
              
              // App name with fade animation
              FadeTransition(
                opacity: _fadeAnimation,
                child: ShimmerWidget(
                  child: Column(
                    children: [
                      Text(
                        'MyGuy',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'AI Chat Assistant',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.accentGold,
                          fontSize: 18,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 60),
              
              // Loading indicator
              FadeTransition(
                opacity: _fadeAnimation,
                child: const LoadingDots(
                  color: AppColors.accentGold,
                  size: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyGuy AI Chat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const ChatScreen(chatSessionId: 0),
    );
  }
}

class Message {
  String text;
  bool isUser;
  bool isLoading;
  String? reasoning;
  String? error;
  String? modelName;

  Message(this.text, this.isUser, this.isLoading, {this.reasoning, this.error, this.modelName});
}

class AnimatedBorderTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Function(String)? onSubmitted;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final bool autofocus;

  const AnimatedBorderTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    this.onSubmitted,
    this.style,
    this.hintStyle,
    this.autofocus = false,
  }) : super(key: key);

  @override
  _AnimatedBorderTextFieldState createState() => _AnimatedBorderTextFieldState();
}

class _AnimatedBorderTextFieldState extends State<AnimatedBorderTextField>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
    
    _animationController.repeat();
    
    if (widget.autofocus) {
      // Add a post frame callback to focus after the widget is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          FocusScope.of(context).requestFocus(_focusNode);
        }
      });
    }
    
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            gradient: _focusNode.hasFocus
                ? SweepGradient(
                    colors: [
                      AppColors.accentGold,
                      AppColors.accentPrimary,
                      AppColors.accentSecondary,
                      AppColors.accentGold,
                    ],
                    stops: const [0.0, 0.33, 0.66, 1.0],
                    transform: GradientRotation(_animation.value * 2 * math.pi),
                  )
                : null,
          ),
          child: Container(
            margin: EdgeInsets.all(_focusNode.hasFocus ? 2.0 : 0.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              color: AppColors.primaryMedium.withOpacity(0.8),
            ),
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              style: widget.style,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: widget.hintStyle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.0),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.0),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
              ),
              onSubmitted: widget.onSubmitted,
            ),
          ),
        );
      },
    );
  }
}

// New AnimatedBorderInputCard widget for seamless input with animated border
class AnimatedBorderInputCard extends StatefulWidget {
  final Widget child;

  const AnimatedBorderInputCard({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  _AnimatedBorderInputCardState createState() => _AnimatedBorderInputCardState();
}

class _AnimatedBorderInputCardState extends State<AnimatedBorderInputCard>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
    
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (hasFocus) {
        setState(() {
          _hasFocus = hasFocus;
        });
      },
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              gradient: _hasFocus
                  ? SweepGradient(
                      colors: [
                        AppColors.accentGold,
                        AppColors.accentPrimary,
                        AppColors.accentSecondary,
                        AppColors.accentGold,
                      ],
                      stops: const [0.0, 0.33, 0.66, 1.0],
                      transform: GradientRotation(_animation.value * 2 * math.pi),
                    )
                  : null,
            ),
            child: Container(
              margin: EdgeInsets.all(_hasFocus ? 2.0 : 0.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                color: AppColors.primaryMedium.withValues(alpha: 0.8),
              ),
              child: widget.child,
            ),
          );
        },
      ),
    );
  }
}

class ChatItemWidget extends StatefulWidget {
  final Map<String, dynamic> session;
  final bool isCurrentSession;
  final VoidCallback? onTap;
  final VoidCallback? onRefresh;

  const ChatItemWidget({
    Key? key,
    required this.session,
    required this.isCurrentSession,
    this.onTap,
    this.onRefresh,
  }) : super(key: key);

  @override
  _ChatItemWidgetState createState() => _ChatItemWidgetState();
}

class _ChatItemWidgetState extends State<ChatItemWidget> {
  bool _showMenu = false;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  void _toggleMenu() {
    setState(() {
      _showMenu = !_showMenu;
    });
  }

  void _hideMenu() {
    setState(() {
      _showMenu = false;
    });
  }

  void _showRenameDialog(BuildContext context, int sessionId, String currentName) {
    final TextEditingController controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.primaryMedium,
          title: const Text(
            'Rename Chat',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter new name',
              hintStyle: const TextStyle(color: Colors.white54),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.accentGold),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.accentGold),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.accentGold, width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  await _dbHelper.updateChatSessionName(sessionId, newName);
                  Navigator.of(context).pop();
                  widget.onRefresh?.call();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Chat renamed successfully!'),
                      backgroundColor: AppColors.accentPrimary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGold,
                foregroundColor: AppColors.primaryDark,
              ),
              child: const Text('Rename'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, int sessionId, String chatName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.primaryMedium,
          title: const Text(
            'Delete Chat',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to delete "$chatName"? This action cannot be undone.',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await _dbHelper.deleteChatSession(sessionId);
                Navigator.of(context).pop();
                widget.onRefresh?.call();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Chat deleted successfully!'),
                    backgroundColor: AppColors.accentPrimary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int sessionId = widget.session['chat_session_id'];
    
    return FutureBuilder<String>(
      future: _dbHelper.getChatSessionName(sessionId),
      builder: (context, nameSnapshot) {
        final chatName = nameSnapshot.data ?? 'Loading...';
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: GradientCard(
            gradient: widget.isCurrentSession 
                ? AppColors.accentGradient 
                : AppColors.cardGradient,
            showShimmer: widget.isCurrentSession,
            onTap: _showMenu ? _hideMenu : widget.onTap,
            onLongPress: _toggleMenu,
            child: Column(
              children: [
                ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: widget.isCurrentSession 
                            ? AppColors.goldGradient 
                            : AppColors.cardGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chat,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  title: Text(
                    chatName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: widget.isCurrentSession 
                          ? FontWeight.bold 
                          : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _showMenu
                      ? GestureDetector(
                          onTap: () {}, // Prevent tap from propagating
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryDark.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.more_vert,
                              color: AppColors.accentGold,
                              size: 16,
                            ),
                          ),
                        )
                      : (widget.isCurrentSession 
                          ? const Icon(
                              Icons.radio_button_checked,
                              color: AppColors.accentGold,
                              size: 16,
                            )
                          : const Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.textSecondary,
                              size: 12,
                            )),
                ),
                // Dropdown menu
                if (_showMenu)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _hideMenu();
                              _showRenameDialog(context, sessionId, chatName);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.accentGold.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.accentGold.withOpacity(0.3),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.edit,
                                    size: 16,
                                    color: AppColors.accentGold,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Rename',
                                    style: TextStyle(
                                      color: AppColors.accentGold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _hideMenu();
                              _showDeleteDialog(context, sessionId, chatName);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.red.withOpacity(0.3),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.delete,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ChatScreen extends StatefulWidget {
  final int chatSessionId;

  const ChatScreen({super.key, required this.chatSessionId});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final List<Message> _messages = [];
  final ScrollController _scrollController = ScrollController();
  late OpenAIService _openAIService;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  String? _currentKey;
  int? _currentKeyId;
  int _currentChatSessionId = 0;
  bool _isRefreshing = false;
  
  // New AI and Voice services
  AIService? _aiService;
  VoiceService? _voiceService;
  String _selectedModel = 'gpt-4o-mini';
  bool _isVoiceMode = false;
  double _soundLevel = 0.0;
  String _voiceText = '';
  Map<int, bool> _expandedReasoning = {}; // Track which message's reasoning is expanded
  
  // Auto-scroll behavior management
  bool _isUserScrolling = false;
  bool _isAtBottom = true;
  bool _shouldAutoScroll = true;
  double _lastScrollPosition = 0.0;
  
  // Lazy loading management
  final List<Message> _allMessages = []; // Complete message list
  final List<Message> _displayedMessages = []; // Currently displayed messages
  static const int _messagesPerPage = 20;
  int _currentPage = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _currentChatSessionId = widget.chatSessionId;
    _setupScrollListener();
    _initApp();
  }
  
  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      
      final currentPosition = _scrollController.position.pixels;
      final maxPosition = _scrollController.position.maxScrollExtent;
      
      // Detect if user is at bottom (within 50 pixels)
      _isAtBottom = (maxPosition - currentPosition) < 50;
      
      // Lazy loading: Load more messages when scrolling up near the top
      if (currentPosition < 200 && !_isLoadingMore && _displayedMessages.length < _allMessages.length) {
        _loadMoreMessages();
      }
      
      // Detect user scrolling up
      if (currentPosition < _lastScrollPosition - 5) {
        setState(() {
          _isUserScrolling = true;
          _shouldAutoScroll = false;
        });
      }
      
      // If user scrolls to bottom, re-enable auto-scroll
      if (_isAtBottom && _isUserScrolling) {
        setState(() {
          _isUserScrolling = false;
          _shouldAutoScroll = true;
        });
      }
      
      _lastScrollPosition = currentPosition;
    });
  }

  Future<void> _refreshChatList() async {
    setState(() {
      _isRefreshing = true;
    });
    await Future.delayed(const Duration(milliseconds: 300)); // Small delay for better UX
    setState(() {
      _isRefreshing = false;
    });
  }

    Future<void> _initApp() async {
      // Get both API keys
      String? openaiKey = await _dbHelper.getOpenAIKey();
      String? openrouterKey = await _dbHelper.getOpenRouterKey();
      
      _currentKey = openaiKey;

      if (_currentKey == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddKeyScreen()),
          );
          if (result == true) {
            openaiKey = await _dbHelper.getOpenAIKey();
            openrouterKey = await _dbHelper.getOpenRouterKey();
            _currentKey = openaiKey;
            
            if (_currentKey != null) {
              _openAIService = OpenAIService(_currentKey!);
              _aiService = AIService(_currentKey!, openRouterKey: openrouterKey);
              _voiceService = VoiceService();
              
              var keys = await _dbHelper.getAllKeys();
              var currentKeyEntry = keys.firstWhere(
                (k) => k['key_value'] == _currentKey && k['key_type'] == 'openai',
                orElse: () => <String, dynamic>{},
              );
              _currentKeyId = currentKeyEntry['id'];

              // Load messages for this chat session from DB
              await _loadMessages();

              setState(() {});
            }
          }
        });
      } else {
        _openAIService = OpenAIService(_currentKey!);
        _aiService = AIService(_currentKey!, openRouterKey: openrouterKey);
        _voiceService = VoiceService();
        
        var keys = await _dbHelper.getAllKeys();
        var currentKeyEntry = keys.firstWhere(
          (k) => k['key_value'] == _currentKey && k['key_type'] == 'openai',
          orElse: () => <String, dynamic>{},
        );
        _currentKeyId = currentKeyEntry['id'];

        // Load messages for this chat session from DB
        await _loadMessages();

        setState(() {});
      }
    }

    Future<void> _loadMessages() async {
      List<Map<String, dynamic>> chats = await _dbHelper.getChatsForSession(widget.chatSessionId);
      List<Message> loadedMessages = chats.map((chat) {
        return Message(
          (chat['is_user'] == 1 ? "You: " : "AI: ") + chat['message'],
          chat['is_user'] == 1,
          false,
        );
      }).toList();

      setState(() {
        _allMessages.clear();
        _allMessages.addAll(loadedMessages);
        _displayedMessages.clear();
        _currentPage = 0;
        
        // Load initial messages (latest messages)
        _loadInitialMessages();
      });

      // Improved auto-scroll with user behavior detection
      void _scrollToBottom() {
        if (mounted && _scrollController.hasClients && _shouldAutoScroll) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      }
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
        // Additional scroll attempts to ensure it reaches the bottom
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
        Future.delayed(const Duration(milliseconds: 300), _scrollToBottom);
      });
    }
    
    void _loadInitialMessages() {
      // Load the most recent messages first
      final totalMessages = _allMessages.length;
      final startIndex = totalMessages > _messagesPerPage ? totalMessages - _messagesPerPage : 0;
      
      _displayedMessages.addAll(_allMessages.sublist(startIndex));
      _currentPage = totalMessages > _messagesPerPage ? 1 : 0;
      
      setState(() {
        _messages.clear();
        _messages.addAll(_displayedMessages);
      });
    }
    
    Future<void> _loadMoreMessages() async {
      if (_isLoadingMore || _displayedMessages.length >= _allMessages.length) return;
      
      setState(() {
        _isLoadingMore = true;
      });
      
      // Simulate loading delay for better UX
      await Future.delayed(const Duration(milliseconds: 300));
      
      final currentDisplayedCount = _displayedMessages.length;
      final remainingMessages = _allMessages.length - currentDisplayedCount;
      final messagesToLoad = remainingMessages > _messagesPerPage ? _messagesPerPage : remainingMessages;
      
      if (messagesToLoad > 0) {
        final startIndex = _allMessages.length - currentDisplayedCount - messagesToLoad;
        final endIndex = _allMessages.length - currentDisplayedCount;
        
        final newMessages = _allMessages.sublist(startIndex, endIndex);
        
        // Remember scroll position to maintain it after adding messages
        final currentScrollPosition = _scrollController.hasClients ? _scrollController.position.pixels : 0.0;
        
        setState(() {
          _displayedMessages.insertAll(0, newMessages);
          _messages.clear();
          _messages.addAll(_displayedMessages);
          _currentPage++;
        });
        
        // Restore scroll position
        if (_scrollController.hasClients) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final newMaxExtent = _scrollController.position.maxScrollExtent;
            final newPosition = currentScrollPosition + (newMaxExtent - currentScrollPosition);
            _scrollController.jumpTo(newPosition.clamp(0.0, newMaxExtent));
          });
        }
      }
      
      setState(() {
        _isLoadingMore = false;
      });
    }

  Future<void> _startNewChatSession() async {
    _currentChatSessionId = 0; // Reset to 0, create on first send
    setState(() {
      _messages.clear();
    });
  }

  Future<void> _sendMessage() async {
    final inputText = _controller.text.trim();
    if (inputText.isEmpty) return;

    // Stop voice mode if active
    if (_isVoiceMode) {
      await _toggleVoiceMode();
    }

    if (_currentChatSessionId == 0) {
      _currentChatSessionId = await _dbHelper.createNewChatSession();
    }

    setState(() {
      _messages.add(Message("You: $inputText", true, false, modelName: _selectedModel));
      _messages.add(Message("", false, true)); // loading indicator
      _controller.clear();
    });

    // Auto-scroll helper
    void _scrollToBottom() {
      if (mounted && _scrollController.hasClients) {
        setState(() {
          _shouldAutoScroll = true;
          _isUserScrolling = false;
        });
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
      Future.delayed(const Duration(milliseconds: 50), _scrollToBottom);
      Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
    });

    // Save user message
    await _dbHelper.insertChat(_currentKeyId!, inputText, true, _currentChatSessionId, modelName: _selectedModel);
    
    print('=== AI Service Request ===');
    print('Model: $_selectedModel');
    print('Session: $_currentChatSessionId');
    print('Message: "$inputText"');
    print('==========================');

    // Voice: Speak waiting phrase
    if (_voiceService != null && _voiceService!.speechEnabled) {
      await _voiceService!.speakWaitingPhrase();
    }

    try {
      // Check if AIService is initialized
      if (_aiService == null) {
        throw Exception('AI Service not initialized');
      }

      // Get conversation history for context
      List<Map<String, String>> conversationHistory = await _dbHelper.getConversationHistory(
        _currentChatSessionId,
        limit: 10,
      );

      // Send to AI service
      final response = await _aiService!.sendMessage(
        inputText,
        _selectedModel,
        conversationHistory: conversationHistory,
      );

      // Handle response
      if (response == null) {
        throw Exception('No response from AI service');
      }

      // Check for errors
      if (response['error'] != null) {
        final errorMsg = response['error'] as String;
        final errorCode = response['error_code'];
        
        // Handle specific error types
        if (response['needs_key'] == true) {
          // OpenRouter key missing
          setState(() {
            _messages.removeLast();
            _messages.add(Message(
              "AI: $errorMsg",
              false,
              false,
              error: errorMsg,
              modelName: _selectedModel,
            ));
          });
          
          // Show dialog to add OpenRouter key
          Future.delayed(Duration.zero, () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: AppColors.primaryMedium,
                title: const Text('OpenRouter API Key Required', style: TextStyle(color: Colors.white)),
                content: const Text(
                  'This model requires an OpenRouter API key. Would you like to add one now?',
                  style: TextStyle(color: Colors.white),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Later', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _navigateToAddKey();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGold,
                      foregroundColor: AppColors.primaryDark,
                    ),
                    child: const Text('Add Key'),
                  ),
                ],
              ),
            );
          });
          return;
        } else if (errorCode == 429) {
          // Rate limit error
          final resetTime = response['rate_limit_reset'];
          if (resetTime != null) {
            await _dbHelper.updateRateLimit('openrouter', resetTime);
          }
          setState(() {
            _messages.removeLast();
            _messages.add(Message(
              "AI: Rate limit exceeded. $errorMsg",
              false,
              false,
              error: errorMsg,
              modelName: _selectedModel,
            ));
          });
          return;
        } else {
          // Generic error
          setState(() {
            _messages.removeLast();
            _messages.add(Message(
              "AI: Error: $errorMsg",
              false,
              false,
              error: errorMsg,
              modelName: _selectedModel,
            ));
          });
          return;
        }
      }

      // Success - extract response data
      final reply = response['reply'] ?? '';
      final inputTokens = response['input_tokens'] ?? 0;
      final outputTokens = response['output_tokens'] ?? 0;
      final reasoning = response['reasoning'];
      
      print('=== Success ===');
      print('Reply: ${reply.substring(0, reply.length > 50 ? 50 : reply.length)}...');
      print('Input Tokens: $inputTokens');
      print('Output Tokens: $outputTokens');
      print('Has Reasoning: ${reasoning != null}');
      print('===============');

      // Save to database
      await _dbHelper.insertChat(
        _currentKeyId!,
        reply,
        false,
        _currentChatSessionId,
        reasoning: reasoning,
        modelName: _selectedModel,
      );
      
      await _dbHelper.insertTokens(
        _currentKeyId!,
        inputTokens,
        outputTokens,
        modelName: _selectedModel,
      );

      // Voice: Speak response
      if (_voiceService != null && _voiceService!.speechEnabled) {
        await _voiceService!.speakResponseReady();
        await _voiceService!.speak(reply);
      }

      // Animate response
      setState(() {
        _messages.removeLast();
        _messages.add(Message(
          "AI: ",
          false,
          false,
          reasoning: reasoning,
          modelName: _selectedModel,
        ));
      });

      // Word-by-word animation
      List<String> words = reply.split(' ');
      int wordIndex = 0;
      Timer.periodic(const Duration(milliseconds: 50), (timer) {
        if (wordIndex < words.length) {
          setState(() {
            _messages.last.text += words[wordIndex] + ' ';
          });
          wordIndex++;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _scrollController.hasClients && _shouldAutoScroll) {
              _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
            }
          });
        } else {
          timer.cancel();
        }
      });
      
    } catch (e) {
      print('=== Error ===');
      print(e.toString());
      print('=============');
      
      setState(() {
        _messages.removeLast();
        _messages.add(Message(
          "AI: Error: ${e.toString()}",
          false,
          false,
          error: e.toString(),
          modelName: _selectedModel,
        ));
      });
    }

    // Final scroll
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }



  Future<void> _navigateToAddKey() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddKeyScreen()),
    );
    if (result == true) {
      // Reload both keys
      String? openaiKey = await _dbHelper.getOpenAIKey();
      String? openrouterKey = await _dbHelper.getOpenRouterKey();
      
      _currentKey = openaiKey;
      
      if (_currentKey != null) {
        _openAIService.updateApiKey(_currentKey!);
        // Reinitialize AIService with both keys
        _aiService = AIService(_currentKey!, openRouterKey: openrouterKey);
        
        var keys = await _dbHelper.getAllKeys();
        var currentKeyEntry = keys.firstWhere(
          (k) => k['key_value'] == _currentKey && k['key_type'] == 'openai',
          orElse: () => <String, dynamic>{},
        );
        _currentKeyId = currentKeyEntry['id'];
        _startNewChatSession();
        setState(() {});
      }
    }
  }

  // Handles mic tap with in-app permission request via platform channel
  Future<void> _handleMicTap() async {
    try {
      const platform = MethodChannel('app.permissions');
      final bool granted = await platform.invokeMethod('requestMicPermission');
      if (!granted) {
        // Show gentle info
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Microphone permission is required for voice input.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }
      await _toggleVoiceMode();
    } on PlatformException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mic permission error: ${e.message ?? e.code}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _toggleVoiceMode() async {
    if (_isVoiceMode) {
      // Stop voice mode
      await _voiceService?.stopListening();
      setState(() {
        _isVoiceMode = false;
        _soundLevel = 0.0;
      });
    } else {
      // Start voice mode
      if (_voiceService == null) {
        _voiceService = VoiceService();
      }
      
      bool initialized = await _voiceService!.initializeSpeech();
      if (!initialized) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Microphone permission denied. Please enable it in settings.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        return;
      }
      
      setState(() {
        _isVoiceMode = true;
        _voiceText = '';
      });
      
      await _voiceService!.startListening(
        onResult: (text) {
          setState(() {
            _voiceText = text;
            _controller.text = text;
          });
        },
        onSoundLevel: (level) {
          setState(() {
            _soundLevel = level;
          });
        },
      );
      
      // Auto-send after 3 seconds of silence
      Future.delayed(const Duration(seconds: 3), () {
        if (_isVoiceMode && _voiceText.isNotEmpty) {
          _sendMessage();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (FocusScope.of(context).hasFocus && MediaQuery.of(context).viewInsets.bottom == 0) {
          FocusScope.of(context).unfocus();
          return false;
        }
        return true;
      },
      child: Scaffold(
      resizeToAvoidBottomInset: true,
      drawerEnableOpenDragGesture: true,
      drawerScrimColor: AppColors.primaryDark.withOpacity(0.8),
      drawerEdgeDragWidth: MediaQuery.of(context).size.width,
      drawer: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: Drawer(
          backgroundColor: Colors.transparent,
          child: GradientBackground(
            gradient: AppColors.cardGradient,
            child: GestureDetector(
              onTap: () {
                // Remove focus to prevent keyboard activation
                FocusScope.of(context).unfocus();
                _controller.clear(); // Clear input field as well
              },
              child: Column(
                children: [
                  // Professional drawer header with gradient
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: AppColors.accentGradient,
                    ),
                    child: SafeArea(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const GlowingIcon(
                              icon: Icons.menu,
                              size: 32,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'MyGuy Menu',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Menu items with gradient cards
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        GradientCard(
                          gradient: AppColors.cardGradient,
                          margin: const EdgeInsets.only(bottom: 12),
                          onTap: () {
                            Navigator.pop(context);
                            _navigateToAddKey();
                          },
                          child: ListTile(
                            leading: const GlowingIcon(
                              icon: Icons.vpn_key,
                              animate: false,
                              color: AppColors.accentGold,
                            ),
                            title: Text(
                              'Add API Key',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Manage your OpenAI keys',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.accentPrimary,
                              size: 16,
                            ),
                          ),
                        ),
                        GradientCard(
                          gradient: AppColors.cardGradient,
                          margin: const EdgeInsets.only(bottom: 12),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const UsedTokensScreen()),
                            );
                          },
                          child: ListTile(
                            leading: const GlowingIcon(
                              icon: Icons.analytics,
                              animate: false,
                              color: AppColors.accentSecondary,
                            ),
                            title: Text(
                              'Token Usage',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'View usage statistics',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.accentPrimary,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Divider with gradient
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.accentPrimary.withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Chat sessions header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const GlowingIcon(
                          icon: Icons.chat_bubble_outline,
                          animate: false,
                          color: AppColors.accentGold,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Recent Chats',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Chat sessions list
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: _dbHelper.getAllChatSessions(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accentGold,
                                strokeWidth: 2,
                              ),
                            );
                          }
                          final sessions = snapshot.data!;
                          if (sessions.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline,
                                    size: 48,
                                    color: AppColors.textSecondary.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No chats yet',
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Start a conversation!',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            );
                          }
                          return ListView.builder(
                            itemCount: sessions.length,
                            itemBuilder: (context, index) {
                              final session = sessions[index];
                              int sessionId = session['chat_session_id'];
                              final isCurrentSession = sessionId == widget.chatSessionId;
                              
                              return ChatItemWidget(
                                session: session,
                                isCurrentSession: isCurrentSession,
                                onRefresh: null, // Disable auto-refresh to prevent constant rebuilds
                                onTap: () async {
                                  Navigator.pop(context);
                                  if (sessionId != widget.chatSessionId) {
                                    // Check if chat is deleted before navigation
                                    final isDeleted = await _dbHelper.isChatSessionDeleted(sessionId);
                                    if (isDeleted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Text('This chat has been deleted and cannot be accessed.'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    Navigator.pushReplacement(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, _) => 
                                            ChatScreen(chatSessionId: sessionId),
                                        transitionsBuilder: (context, animation, _, child) {
                                          return FadeTransition(
                                            opacity: animation,
                                            child: child,
                                          );
                                        },
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      
      // Professional AppBar with gradient background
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
            leading: Builder(
              builder: (context) => IconButton(
                icon: const GlowingIcon(
                  icon: Icons.menu,
                  animate: false,
                  size: 26,
                ),
                onPressed: () {
                  // Clear focus completely before opening drawer
                  FocusScope.of(context).unfocus();
                  SystemChannels.textInput.invokeMethod('TextInput.hide');
                  _controller.clear();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      Scaffold.of(context).openDrawer();
                    }
                  });
                },
              ),
            ),
            title: ShimmerWidget(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentGold.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.smart_toy,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'MyGuy',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const GlowingIcon(
                  icon: Icons.add_circle_outline,
                  animate: false,
                  color: AppColors.accentSecondary,
                  size: 26,
                ),
                onPressed: _startNewChatSession,
                tooltip: 'Start New Chat',
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
      body: GradientBackground(
        gradient: AppColors.primaryGradient,
        animationType: AnimationType.chat,
        showAnimatedParticles: true,
        child: Stack(
          children: [
             GestureDetector(
        onHorizontalDragUpdate: (details) {
          if (details.delta.dx > 10) {
            // Clear focus completely before opening drawer
            FocusScope.of(context).unfocus();
            SystemChannels.textInput.invokeMethod('TextInput.hide');
            _controller.clear();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Scaffold.of(context).openDrawer();
              }
            });
          }
        },
        onTap: () {
          FocusScope.of(context).unfocus();
        },
              child: Column(
            children: [
              // Messages list with professional gradient bubbles
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.primaryDark.withOpacity(0.1),
                        AppColors.primaryMedium.withOpacity(0.2),
                      ],
                    ),
                  ),
                  child: _messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: AppColors.cardGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accentPrimary.withOpacity(0.3),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.smart_toy,
                                  size: 48,
                                  color: AppColors.accentGold,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ShimmerWidget(
                                child: Text(
                                  'Hello! I\'m MyGuy',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'How can I help you today?',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            // Loading indicator for older messages
                            if (_isLoadingMore)
                              Container(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.accentGold,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Loading older messages...',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            
                            // Show message count indicator
                            if (_displayedMessages.length < _allMessages.length && !_isLoadingMore)
                              Container(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  'Showing ${_displayedMessages.length} of ${_allMessages.length} messages',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            
                            // Messages list
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                            final message = _messages[index];
                            final isUser = message.isUser;
                            final displayText = message.isLoading 
                                ? '' 
                                : (isUser 
                                    ? (message.text.length > 5 ? message.text.substring(5) : '') 
                                    : (message.text.length > 4 ? message.text.substring(4) : ''));
                            
                            return Padding(
                              padding: EdgeInsets.only(
                                top: index == 0 ? 8.0 : 4.0, 
                                bottom: 8.0,
                              ),
                              child: Column(
                                crossAxisAlignment: isUser 
                                    ? CrossAxisAlignment.end 
                                    : CrossAxisAlignment.start,
                                children: [
                                  // Message bubble with gradient
                                  Container(
                                    constraints: BoxConstraints(
                                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                                    ),
                                    child: GradientMessageBubble(
                                      text: displayText,
                                      isUser: isUser,
                                      isLoading: message.isLoading,
                                    ),
                                  ),
                                  
                                  // Reasoning widget for AI messages
                                  if (!isUser && message.reasoning != null && message.reasoning!.isNotEmpty)
                                    Container(
                                      constraints: BoxConstraints(
                                        maxWidth: MediaQuery.of(context).size.width * 0.8,
                                      ),
                                      child: ReasoningWidget(
                                        reasoning: message.reasoning!,
                                        isExpanded: _expandedReasoning[index] ?? false,
                                        onToggle: () {
                                          setState(() {
                                            _expandedReasoning[index] = !(_expandedReasoning[index] ?? false);
                                          });
                                        },
                                      ),
                                    ),
                                  
                                  // Error display for AI messages
                                  if (!isUser && message.error != null && message.error!.isNotEmpty)
                                    Container(
                                      margin: const EdgeInsets.only(top: 8),
                                      padding: const EdgeInsets.all(12),
                                      constraints: BoxConstraints(
                                        maxWidth: MediaQuery.of(context).size.width * 0.8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.red.withOpacity(0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            color: Colors.red[300],
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              message.error!,
                                              style: TextStyle(
                                                color: Colors.red[300],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  
                                  // Copy button for user messages
                                  if (isUser && !message.isLoading && displayText.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4, right: 8),
                                      child: GestureDetector(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: displayText));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Message copied!'),
                                              backgroundColor: AppColors.accentPrimary,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryMedium.withOpacity(0.7),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.copy,
                                            size: 14,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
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
              ),
              
              // Two-row input card with animated border on the card (not the field)
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryMedium.withOpacity(0.3),
                      AppColors.primaryDark.withOpacity(0.8),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: AnimatedBorderInputCard(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Row 1: Single seamless TextField
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryDark.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: TextField(
                              controller: _controller,
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                              decoration: const InputDecoration(
                                hintText: "What's on your mind...",
                                hintStyle: TextStyle(color: Colors.white54),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              onSubmitted: (value) {
                                if (!value.endsWith('\n')) {
                                  _sendMessage();
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Row 2: Actions (+ image on left, model/mic/send on right)
                          Row(
                            children: [
                              // + Image button (left)
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: AppColors.accentGold),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Image selection coming soon!'),
                                      backgroundColor: AppColors.accentPrimary,
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                },
                                tooltip: 'Add Image',
                              ),
                              const Spacer(),
                              // Model selector (right)
                              PopupMenuButton<String>(
                                icon: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentPrimary.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.memory,
                                    color: AppColors.accentPrimary,
                                    size: 20,
                                  ),
                                ),
                                tooltip: 'Select Model',
                                onSelected: (String modelId) {
                                  setState(() {
                                    _selectedModel = modelId;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Model changed to: ${AIService.availableModels.firstWhere((m) => m.id == modelId).displayName}'),
                                      backgroundColor: AppColors.accentPrimary,
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                },
                                itemBuilder: (BuildContext context) {
                                  return AIService.availableModels.map((model) {
                                    return PopupMenuItem<String>(
                                      value: model.id,
                                      child: Row(
                                        children: [
                                          Icon(
                                            _selectedModel == model.id ? Icons.check_circle : Icons.circle_outlined,
                                            color: _selectedModel == model.id ? AppColors.accentGold : AppColors.textSecondary,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  model.displayName,
                                                  style: TextStyle(
                                                    color: _selectedModel == model.id ? AppColors.accentGold : AppColors.textPrimary,
                                                    fontWeight: _selectedModel == model.id ? FontWeight.bold : FontWeight.normal,
                                                  ),
                                                ),
                                                Text(
                                                  model.provider,
                                                  style: const TextStyle(
                                                    color: AppColors.textSecondary,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList();
                                },
                              ),
                              // Mic button
                              IconButton(
                                icon: Icon(
                                  _isVoiceMode ? Icons.mic : Icons.mic_none,
                                  color: _isVoiceMode ? Colors.red : AppColors.accentSecondary,
                                ),
                                onPressed: _handleMicTap,
                                tooltip: 'Voice Input',
                              ),
                              // Send button
                              Container(
                                decoration: BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accentPrimary.withOpacity(0.3),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.arrow_upward, color: Colors.white),
                                  onPressed: _sendMessage,
                                  tooltip: 'Send',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
            ),
          
          // Scroll indicator when auto-scroll is disabled
          if (!_shouldAutoScroll && _isUserScrolling)
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _shouldAutoScroll = true;
                      _isUserScrolling = false;
                    });
                    if (_scrollController.hasClients) {
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentPrimary.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_downward,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          
          // Voice animation overlay
          if (_isVoiceMode)
            Positioned.fill(
              child: VoiceAnimationOverlay(
                isListening: _isVoiceMode,
                soundLevel: _soundLevel,
                onCancel: () {
                  _toggleVoiceMode();
                },
              ),
            ),
          ],
        ),
      ),
      )
    );
  }
}
