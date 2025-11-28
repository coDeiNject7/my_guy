import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'theme/app_theme.dart';
import 'widgets/gradient_widgets.dart';
import 'main.dart'; // Import for ChatScreen

class UsedTokensScreen extends StatefulWidget {
  const UsedTokensScreen({super.key});

  @override
  _UsedTokensScreenState createState() => _UsedTokensScreenState();
}

class _UsedTokensScreenState extends State<UsedTokensScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _keysWithTokens = [];
  List<Map<String, dynamic>> _chatSessions = [];
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _keysWithTokens = await _dbHelper.getAllKeysWithTokens();
    for (var key in _keysWithTokens) {
      key['date_tokens'] = await _dbHelper.getTokensForDate(key['id'], _selectedDate);
      key['hour_tokens'] = await _dbHelper.getTokensLastHour(key['id']);
      key['total_messages'] = await _dbHelper.getTotalUserMessagesForKey(key['id']);
      key['date_messages'] = await _dbHelper.getUserMessagesForDate(key['id'], _selectedDate);
      key['hour_messages'] = await _dbHelper.getUserMessagesLastHour(key['id']);
    }
    List<Map<String, dynamic>> sessions = await _dbHelper.getAllChatSessionsForTokenUsage();
    _chatSessions = [];
    for (var session in sessions) {
      var mutableSession = Map<String, dynamic>.from(session);
      mutableSession['title'] = await _dbHelper.getChatSessionName(session['chat_session_id']);
      var tokenData = await _dbHelper.getTokensForChatSession(session['chat_session_id']);
      mutableSession['input_messages'] = tokenData['input_messages'];
      mutableSession['output_messages'] = tokenData['output_messages'];
      _chatSessions.add(mutableSession);
    }
    setState(() {});
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadData();
    }
  }
  
  Future<void> _navigateToChatSession(int chatSessionId, bool isDeleted) async {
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
    
    // Navigate to chat session
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, _) => 
            ChatScreen(chatSessionId: chatSessionId),
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }



  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 18,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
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
                  icon: Icons.analytics,
                  animate: false,
                  color: AppColors.accentSecondary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Token Analytics',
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
                  icon: Icons.calendar_today,
                  animate: false,
                  color: AppColors.accentGold,
                  size: 22,
                ),
                onPressed: () => _selectDate(context),
                tooltip: 'Select Date',
              ),
              IconButton(
                icon: const GlowingIcon(
                  icon: Icons.refresh,
                  animate: false,
                  color: AppColors.accentPrimary,
                  size: 22,
                ),
                onPressed: _loadData,
                tooltip: 'Refresh Data',
              ),
              const SizedBox(width: 8),
            ],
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
                // Selected date indicator
                GradientCard(
                  gradient: AppColors.accentGradient,
                  margin: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    children: [
                      const GlowingIcon(
                        icon: Icons.calendar_today,
                        animate: false,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Showing data for:',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textPrimary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedDate.toLocal().toString().split(' ')[0],
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: AppColors.textPrimary,
                      ),
                    ],
                  ),
                ),
                
                // API Keys section
                if (_keysWithTokens.isNotEmpty) ...[
                  Row(
                    children: [
                      const GlowingIcon(
                        icon: Icons.vpn_key,
                        animate: false,
                        color: AppColors.accentGold,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'API Key Analytics',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${_keysWithTokens.length}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.accentGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  ..._keysWithTokens.map((keyData) {
                    final isCurrent = keyData['is_current'] == 1;
                    final totalTokens = keyData['total_input'] + keyData['total_output'];
                    final dailyTokens = keyData['date_tokens']['total_input'] + keyData['date_tokens']['total_output'];
                    final hourlyTokens = keyData['hour_tokens']['total_input'] + keyData['hour_tokens']['total_output'];
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: GradientCard(
                        gradient: isCurrent ? AppColors.goldGradient : AppColors.cardGradient,
                        showShimmer: isCurrent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Key header with status
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: isCurrent 
                                          ? AppColors.accentGradient 
                                          : AppColors.cardGradient,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isCurrent ? Icons.star : Icons.key,
                                      color: AppColors.textPrimary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${keyData['key_value'].substring(0, 15)}...${keyData['key_value'].substring(keyData['key_value'].length - 4)}',
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontFamily: 'monospace',
                                          fontWeight: FontWeight.bold,
                                          color: isCurrent ? AppColors.accentGold : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isCurrent 
                                              ? AppColors.accentGold.withOpacity(0.2)
                                              : AppColors.primaryMedium.withOpacity(0.5),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isCurrent ? 'ACTIVE KEY' : 'INACTIVE',
                                          style: TextStyle(
                                            color: isCurrent ? AppColors.accentGold : AppColors.textSecondary,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Overall statistics grid
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: AppColors.cardGradient,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentPrimary.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.analytics,
                                        color: AppColors.accentSecondary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Total Usage Statistics',
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Input',
                                          keyData['total_input'].toString(),
                                          Icons.input,
                                          AppColors.accentPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Output',
                                          keyData['total_output'].toString(),
                                          Icons.output,
                                          AppColors.accentSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Total Tokens',
                                          totalTokens.toString(),
                                          Icons.token,
                                          AppColors.accentGold,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Messages',
                                          keyData['total_messages'].toString(),
                                          Icons.message,
                                          AppColors.accentOrange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Daily usage section
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.accentSecondary.withOpacity(0.1),
                                    AppColors.accentSecondary.withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentSecondary.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.today,
                                        color: AppColors.accentSecondary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Daily Usage (${_selectedDate.toLocal().toString().split(' ')[0]})',
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.accentSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Input',
                                          keyData['date_tokens']['total_input'].toString(),
                                          Icons.input,
                                          AppColors.accentPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Output',
                                          keyData['date_tokens']['total_output'].toString(),
                                          Icons.output,
                                          AppColors.accentSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Total',
                                          dailyTokens.toString(),
                                          Icons.token,
                                          AppColors.accentGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Center(
                                    child: _buildStatCard(
                                      context,
                                      'Daily Messages',
                                      keyData['date_messages'].toString(),
                                      Icons.message,
                                      AppColors.accentOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Hourly usage section
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.accentPrimary.withOpacity(0.1),
                                    AppColors.accentPrimary.withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentPrimary.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const GlowingIcon(
                                        icon: Icons.schedule,
                                        animate: true,
                                        color: AppColors.accentPrimary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Last Hour Usage',
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.accentPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Input',
                                          keyData['hour_tokens']['total_input'].toString(),
                                          Icons.input,
                                          AppColors.accentPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Output',
                                          keyData['hour_tokens']['total_output'].toString(),
                                          Icons.output,
                                          AppColors.accentSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildStatCard(
                                          context,
                                          'Total',
                                          hourlyTokens.toString(),
                                          Icons.token,
                                          AppColors.accentGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Center(
                                    child: _buildStatCard(
                                      context,
                                      'Hourly Messages',
                                      keyData['hour_messages'].toString(),
                                      Icons.message,
                                      AppColors.accentOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
                
                const SizedBox(height: 32),
                
                // Chat Sessions section
                if (_chatSessions.isNotEmpty) ...[
                  Row(
                    children: [
                      const GlowingIcon(
                        icon: Icons.chat_bubble_outline,
                        animate: false,
                        color: AppColors.accentOrange,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Chat Sessions',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${_chatSessions.length}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.accentOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  ..._chatSessions.map((session) {
                    final bool isDeleted = session['is_deleted'] == 1;
                    final int inputMessages = session['input_messages'] ?? 0;
                    final int outputMessages = session['output_messages'] ?? 0;
                    final int totalMessages = session['total_messages'] ?? 0;
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: GradientCard(
                        gradient: isDeleted 
                            ? LinearGradient(
                                colors: [
                                  Colors.red.withOpacity(0.1),
                                  Colors.red.withOpacity(0.05),
                                ],
                              )
                            : AppColors.cardGradient,
                        child: Column(
                          children: [
                            ListTile(
                              leading: CircleAvatar(
                                radius: 16,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: isDeleted 
                                        ? LinearGradient(
                                            colors: [
                                              Colors.red.withOpacity(0.7),
                                              Colors.red.withOpacity(0.5),
                                            ],
                                          )
                                        : AppColors.accentGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isDeleted ? Icons.delete : Icons.chat,
                                    color: AppColors.textPrimary,
                                    size: 16,
                                  ),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      session['title'] ?? 'Unnamed Chat',
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        decoration: isDeleted ? TextDecoration.lineThrough : null,
                                        color: isDeleted ? Colors.red : null,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isDeleted)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.red.withOpacity(0.5),
                                          width: 1,
                                        ),
                                      ),
                                      child: const Text(
                                        'DELETED',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Text(
                                'Total Messages: $totalMessages',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isDeleted 
                                      ? Colors.red.withOpacity(0.7)
                                      : AppColors.textSecondary,
                                ),
                              ),
                              trailing: GestureDetector(
                                onTap: () => _navigateToChatSession(session['chat_session_id'], isDeleted),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: isDeleted 
                                        ? Colors.red.withOpacity(0.1)
                                        : AppColors.accentGold.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    isDeleted ? Icons.warning : Icons.arrow_forward_ios,
                                    size: 16,
                                    color: isDeleted ? Colors.red : AppColors.accentGold,
                                  ),
                                ),
                              ),
                            ),
                            // Token usage details
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'User Messages',
                                      inputMessages.toString(),
                                      Icons.person,
                                      isDeleted ? Colors.red.withOpacity(0.7) : AppColors.accentPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'AI Responses',
                                      outputMessages.toString(),
                                      Icons.smart_toy,
                                      isDeleted ? Colors.red.withOpacity(0.7) : AppColors.accentSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ] else if (_keysWithTokens.isEmpty) ...[
                  // Empty state when no data is available
                  Center(
                    child: GradientCard(
                      gradient: AppColors.cardGradient,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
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
                              Icons.analytics_outlined,
                              size: 48,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No Analytics Data',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Start using the chat to see your token usage statistics here.',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          GradientButton(
                            text: 'Start Chatting',
                            icon: Icons.chat,
                            onPressed: () => Navigator.pop(context),
                            gradient: AppColors.accentGradient,
                            showShimmer: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
