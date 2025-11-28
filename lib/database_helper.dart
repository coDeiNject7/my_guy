import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'chat_ai.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE keys (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_value TEXT NOT NULL,
        is_current INTEGER DEFAULT 0,
        key_type TEXT DEFAULT 'openai',
        rate_limit_reset TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE chats (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_id INTEGER,
        message TEXT NOT NULL,
        is_user INTEGER NOT NULL,
        reasoning TEXT,
        model_name TEXT,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        chat_session_id INTEGER,
        FOREIGN KEY (key_id) REFERENCES keys (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE tokens (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_id INTEGER,
        input_tokens INTEGER,
        output_tokens INTEGER,
        model_name TEXT,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (key_id) REFERENCES keys (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE chat_sessions (
        id INTEGER PRIMARY KEY,
        custom_name TEXT,
        is_deleted INTEGER DEFAULT 0,
        is_archived INTEGER DEFAULT 0,
        folder_id INTEGER,
        password TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (folder_id) REFERENCES folders (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        password TEXT,
        is_deleted INTEGER DEFAULT 0,
        is_archived INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE deleted_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_type TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        title TEXT,
        total_messages INTEGER DEFAULT 0,
        input_tokens INTEGER DEFAULT 0,
        output_tokens INTEGER DEFAULT 0,
        deleted_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE password_manager (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        master_password TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add chat_sessions table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS chat_sessions (
          id INTEGER PRIMARY KEY,
          custom_name TEXT,
          is_deleted INTEGER DEFAULT 0,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      
      // Migrate existing chat sessions
      List<Map<String, dynamic>> existingSessions = await db.rawQuery('''
        SELECT DISTINCT chat_session_id, MIN(timestamp) as created_at
        FROM chats
        GROUP BY chat_session_id
      ''');
      
      for (var session in existingSessions) {
        await db.insert('chat_sessions', {
          'id': session['chat_session_id'],
          'created_at': session['created_at'],
          'updated_at': session['created_at'],
        });
      }
    }
    
    if (oldVersion < 3) {
      // Add new columns to existing tables
      await db.execute('ALTER TABLE keys ADD COLUMN key_type TEXT DEFAULT "openai"');
      await db.execute('ALTER TABLE keys ADD COLUMN rate_limit_reset TEXT');
      await db.execute('ALTER TABLE chats ADD COLUMN reasoning TEXT');
      await db.execute('ALTER TABLE chats ADD COLUMN model_name TEXT');
      await db.execute('ALTER TABLE tokens ADD COLUMN model_name TEXT');
      await db.execute('ALTER TABLE chat_sessions ADD COLUMN is_archived INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE chat_sessions ADD COLUMN folder_id INTEGER');
      await db.execute('ALTER TABLE chat_sessions ADD COLUMN password TEXT');
      
      // Create new tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS folders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          password TEXT,
          is_deleted INTEGER DEFAULT 0,
          is_archived INTEGER DEFAULT 0,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS deleted_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          item_type TEXT NOT NULL,
          item_id INTEGER NOT NULL,
          title TEXT,
          total_messages INTEGER DEFAULT 0,
          input_tokens INTEGER DEFAULT 0,
          output_tokens INTEGER DEFAULT 0,
          deleted_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS password_manager (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          master_password TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');
    }
  }

  // Keys methods
  Future<int> insertKey(String keyValue, bool isCurrent, {String keyType = 'openai'}) async {
    Database db = await database;
    if (isCurrent) {
      await db.update('keys', {'is_current': 0}, where: 'is_current = ?', whereArgs: [1]);
    }
    return await db.insert('keys', {
      'key_value': keyValue,
      'is_current': isCurrent ? 1 : 0,
      'key_type': keyType,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<String?> getOpenAIKey() async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query('keys', where: 'key_type = ?', whereArgs: ['openai'], limit: 1);
    if (result.isNotEmpty) {
      return result.first['key_value'];
    }
    return null;
  }

  Future<String?> getOpenRouterKey() async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query('keys', where: 'key_type = ?', whereArgs: ['openrouter'], limit: 1);
    if (result.isNotEmpty) {
      return result.first['key_value'];
    }
    return null;
  }

  Future<void> saveOpenRouterKey(String keyValue) async {
    Database db = await database;
    // Delete existing OpenRouter key
    await db.delete('keys', where: 'key_type = ?', whereArgs: ['openrouter']);
    // Insert new key
    await db.insert('keys', {
      'key_value': keyValue,
      'is_current': 0,
      'key_type': 'openrouter',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, dynamic>?> getRateLimitResetTime() async {
    Database db = await database;
    // Check both OpenAI and OpenRouter keys for rate limit
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT rate_limit_reset as reset_time, key_type 
      FROM keys 
      WHERE rate_limit_reset IS NOT NULL 
      ORDER BY rate_limit_reset DESC 
      LIMIT 1
    ''');
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<void> updateRateLimit(String keyType, String resetTime) async {
    Database db = await database;
    await db.update('keys', {'rate_limit_reset': resetTime}, where: 'key_type = ?', whereArgs: [keyType]);
  }

  Future<String?> getRateLimitReset(String keyType) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query('keys', where: 'key_type = ?', whereArgs: [keyType], limit: 1);
    if (result.isNotEmpty && result.first['rate_limit_reset'] != null) {
      return result.first['rate_limit_reset'];
    }
    return null;
  }

  Future<String?> getCurrentKey() async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query('keys', where: 'is_current = ?', whereArgs: [1], limit: 1);
    if (result.isNotEmpty) {
      return result.first['key_value'];
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getAllKeys() async {
    Database db = await database;
    return await db.query('keys', orderBy: 'created_at DESC');
  }

  Future<void> setCurrentKey(int keyId) async {
    Database db = await database;
    await db.update('keys', {'is_current': 0}, where: 'is_current = ?', whereArgs: [1]);
    await db.update('keys', {'is_current': 1}, where: 'id = ?', whereArgs: [keyId]);
  }

  // Chats methods
  Future<int> insertChat(int keyId, String message, bool isUser, int chatSessionId, {String? reasoning, String? modelName}) async {
    Database db = await database;
    return await db.insert('chats', {
      'key_id': keyId,
      'message': message,
      'is_user': isUser ? 1 : 0,
      'reasoning': reasoning,
      'model_name': modelName,
      'timestamp': DateTime.now().toIso8601String(),
      'chat_session_id': chatSessionId,
    });
  }

  Future<List<Map<String, dynamic>>> getChatsForSession(int chatSessionId) async {
    Database db = await database;
    return await db.query('chats', where: 'chat_session_id = ?', whereArgs: [chatSessionId], orderBy: 'timestamp ASC');
  }

  Future<int> createNewChatSession() async {
    Database db = await database;
    int sessionId = DateTime.now().millisecondsSinceEpoch;
    await db.insert('chat_sessions', {
      'id': sessionId,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
    return sessionId;
  }

  // Tokens methods
  Future<int> insertTokens(int keyId, int inputTokens, int outputTokens, {String? modelName}) async {
    Database db = await database;
    return await db.insert('tokens', {
      'key_id': keyId,
      'input_tokens': inputTokens,
      'output_tokens': outputTokens,
      'model_name': modelName,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, dynamic>> getTotalTokensForKey(int keyId) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT SUM(input_tokens) as total_input, SUM(output_tokens) as total_output
      FROM tokens
      WHERE key_id = ?
    ''', [keyId]);
    if (result.isNotEmpty && result.first['total_input'] != null) {
      return {
        'total_input': result.first['total_input'],
        'total_output': result.first['total_output'],
      };
    }
    return {'total_input': 0, 'total_output': 0};
  }

  Future<List<Map<String, dynamic>>> getAllKeysWithTokens() async {
    Database db = await database;
    List<Map<String, dynamic>> keys = await db.query('keys');
    List<Map<String, dynamic>> keysWithTokens = [];
    for (var key in keys) {
      Map<String, dynamic> tokens = await getTotalTokensForKey(key['id']);
      keysWithTokens.add({
        ...key,
        'total_input': tokens['total_input'],
        'total_output': tokens['total_output'],
      });
    }
    return keysWithTokens;
  }

  Future<Map<String, dynamic>> getTokensForDate(int keyId, DateTime date) async {
    Database db = await database;
    String dateStr = date.toIso8601String().substring(0, 10);
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT SUM(input_tokens) as total_input, SUM(output_tokens) as total_output
      FROM tokens
      WHERE key_id = ? AND date(timestamp) = ?
    ''', [keyId, dateStr]);
    if (result.isNotEmpty && result.first['total_input'] != null) {
      return {
        'total_input': result.first['total_input'],
        'total_output': result.first['total_output'],
      };
    }
    return {'total_input': 0, 'total_output': 0};
  }

  Future<Map<String, dynamic>> getTokensLastHour(int keyId) async {
    Database db = await database;
    DateTime oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
    String dateStr = oneHourAgo.toIso8601String();
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT SUM(input_tokens) as total_input, SUM(output_tokens) as total_output
      FROM tokens
      WHERE key_id = ? AND timestamp >= ?
    ''', [keyId, dateStr]);
    if (result.isNotEmpty && result.first['total_input'] != null) {
      return {
        'total_input': result.first['total_input'],
        'total_output': result.first['total_output'],
      };
    }
    return {'total_input': 0, 'total_output': 0};
  }

  Future<int> getTotalUserMessagesForKey(int keyId) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.rawQuery('SELECT COUNT(*) as count FROM chats WHERE key_id = ? AND is_user = 1', [keyId]);
    return result.first['count'] ?? 0;
  }

  Future<int> getUserMessagesForDate(int keyId, DateTime date) async {
    Database db = await database;
    String dateStr = date.toIso8601String().substring(0, 10);
    List<Map<String, dynamic>> result = await db.rawQuery('SELECT COUNT(*) as count FROM chats WHERE key_id = ? AND is_user = 1 AND date(timestamp) = ?', [keyId, dateStr]);
    return result.first['count'] ?? 0;
  }

  Future<int> getUserMessagesLastHour(int keyId) async {
    Database db = await database;
    DateTime oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
    String dateStr = oneHourAgo.toIso8601String();
    List<Map<String, dynamic>> result = await db.rawQuery('SELECT COUNT(*) as count FROM chats WHERE key_id = ? AND is_user = 1 AND timestamp >= ?', [keyId, dateStr]);
    return result.first['count'] ?? 0;
  }

  // Chat sessions methods


  Future<List<Map<String, dynamic>>> getAllChatSessions() async {
    Database db = await database;
    List<Map<String, dynamic>> sessions = await db.rawQuery('''
      SELECT 
        cs.id as chat_session_id,
        cs.custom_name,
        cs.is_deleted,
        cs.created_at,
        cs.updated_at,
        MAX(c.timestamp) as last_message_time, 
        SUM(CASE WHEN c.is_user = 1 THEN 1 ELSE 0 END) as message_count
      FROM chat_sessions cs
      LEFT JOIN chats c ON cs.id = c.chat_session_id
      WHERE cs.is_deleted = 0
      GROUP BY cs.id
      ORDER BY last_message_time DESC
    ''');
    return sessions;
  }

  Future<void> deleteChatSession(int sessionId) async {
    Database db = await database;
    await db.update('chat_sessions', {
      'is_deleted': 1,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [sessionId]);
  }

  Future<String> getChatSessionName(int sessionId) async {
    final db = await database;
    final session = await db.query('chat_sessions', where: 'id = ?', whereArgs: [sessionId], limit: 1);
    if (session.isNotEmpty && (session.first['custom_name'] != null) && (session.first['custom_name'] as String).isNotEmpty) {
      return session.first['custom_name'] as String;
    }

    // Fallback: get first user message as title
    final result = await db.query(
      'chats',
      where: 'chat_session_id = ? AND is_user = ?',
      whereArgs: [sessionId, 1],
      orderBy: 'timestamp ASC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      String message = result.first['message'] as String;
      if (message.length > 20) {
        return message.substring(0, 20) + "...";
      } else {
        return message;
      }
    }

    return "Unnamed Chat";
  }

  Future<void> updateChatSessionName(int sessionId, String name) async {
    final db = await database;
    await db.update('chat_sessions', {
      'custom_name': name,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [sessionId]);
  }

  Future<String> getFirstMessageForSession(int sessionId) async {
    Database db = await database;
    List<Map<String, dynamic>> chats = await db.query('chats', where: 'chat_session_id = ?', whereArgs: [sessionId], orderBy: 'timestamp ASC', limit: 1);
    if (chats.isNotEmpty) {
      return chats.first['message'] as String;
    }
    return 'Empty chat';
  }

  Future<bool> isChatSessionDeleted(int sessionId) async {
    final db = await database;
    final session = await db.query('chat_sessions', where: 'id = ?', whereArgs: [sessionId], limit: 1);
    if (session.isNotEmpty) {
      return session.first['is_deleted'] == 1;
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> getAllChatSessionsForTokenUsage() async {
    Database db = await database;
    List<Map<String, dynamic>> sessions = await db.rawQuery('''
      SELECT 
        cs.id as chat_session_id,
        cs.custom_name,
        cs.is_deleted,
        cs.created_at,
        cs.updated_at,
        MAX(c.timestamp) as last_message_time, 
        SUM(CASE WHEN c.is_user = 1 THEN 1 ELSE 0 END) as message_count,
        COUNT(c.id) as total_messages
      FROM chat_sessions cs
      LEFT JOIN chats c ON cs.id = c.chat_session_id
      GROUP BY cs.id
      ORDER BY last_message_time DESC
    ''');
    return sessions;
  }

  Future<Map<String, dynamic>> getTokensForChatSession(int sessionId) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT 
        COUNT(CASE WHEN c.is_user = 1 THEN 1 END) as input_messages,
        COUNT(CASE WHEN c.is_user = 0 THEN 1 END) as output_messages
      FROM chats c
      WHERE c.chat_session_id = ?
    ''', [sessionId]);
    
    if (result.isNotEmpty) {
      return {
        'input_messages': result.first['input_messages'] ?? 0,
        'output_messages': result.first['output_messages'] ?? 0,
      };
    }
    return {'input_messages': 0, 'output_messages': 0};
  }

  // Folder methods
  Future<int> createFolder(String name, {String? password}) async {
    Database db = await database;
    return await db.insert('folders', {
      'name': name,
      'password': password,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getAllFolders() async {
    Database db = await database;
    return await db.query('folders', where: 'is_deleted = ?', whereArgs: [0], orderBy: 'created_at DESC');
  }

  Future<void> updateFolder(int folderId, String name) async {
    Database db = await database;
    await db.update('folders', {
      'name': name,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [folderId]);
  }

  Future<void> deleteFolder(int folderId) async {
    Database db = await database;
    
    // Track deleted folder
    var folder = await db.query('folders', where: 'id = ?', whereArgs: [folderId], limit: 1);
    if (folder.isNotEmpty) {
      var stats = await getFolderStats(folderId);
      await db.insert('deleted_items', {
        'item_type': 'folder',
        'item_id': folderId,
        'title': folder.first['name'],
        'total_messages': stats['total_messages'],
        'input_tokens': stats['input_tokens'],
        'output_tokens': stats['output_tokens'],
        'deleted_at': DateTime.now().toIso8601String(),
      });
    }
    
    await db.update('folders', {
      'is_deleted': 1,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [folderId]);
  }

  Future<void> setFolderPassword(int folderId, String? password) async {
    Database db = await database;
    await db.update('folders', {
      'password': password,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [folderId]);
  }

  Future<bool> verifyFolderPassword(int folderId, String password) async {
    Database db = await database;
    var result = await db.query('folders', where: 'id = ? AND password = ?', whereArgs: [folderId, password], limit: 1);
    return result.isNotEmpty;
  }

  Future<bool> isFolderLocked(int folderId) async {
    Database db = await database;
    var result = await db.query('folders', where: 'id = ?', whereArgs: [folderId], limit: 1);
    if (result.isNotEmpty) {
      return result.first['password'] != null && (result.first['password'] as String).isNotEmpty;
    }
    return false;
  }

  Future<Map<String, dynamic>> getFolderStats(int folderId) async {
    Database db = await database;
    var result = await db.rawQuery('''
      SELECT 
        COUNT(DISTINCT cs.id) as total_sessions,
        COUNT(c.id) as total_messages,
        SUM(CASE WHEN c.is_user = 1 THEN 1 ELSE 0 END) as user_messages
      FROM chat_sessions cs
      LEFT JOIN chats c ON cs.id = c.chat_session_id
      WHERE cs.folder_id = ? AND cs.is_deleted = 0
    ''', [folderId]);
    
    if (result.isNotEmpty) {
      return {
        'total_sessions': result.first['total_sessions'] ?? 0,
        'total_messages': result.first['total_messages'] ?? 0,
        'user_messages': result.first['user_messages'] ?? 0,
        'input_tokens': 0,
        'output_tokens': 0,
      };
    }
    return {'total_sessions': 0, 'total_messages': 0, 'user_messages': 0, 'input_tokens': 0, 'output_tokens': 0};
  }

  // Chat session folder methods
  Future<List<Map<String, dynamic>>> getChatSessionsInFolder(int folderId) async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT 
        cs.id as chat_session_id,
        cs.custom_name,
        cs.password,
        cs.is_deleted,
        cs.created_at,
        cs.updated_at,
        MAX(c.timestamp) as last_message_time,
        COUNT(c.id) as message_count
      FROM chat_sessions cs
      LEFT JOIN chats c ON cs.id = c.chat_session_id
      WHERE cs.folder_id = ? AND cs.is_deleted = 0
      GROUP BY cs.id
      ORDER BY last_message_time DESC
    ''', [folderId]);
  }

  Future<void> moveChatSessionToFolder(int sessionId, int? folderId) async {
    Database db = await database;
    await db.update('chat_sessions', {
      'folder_id': folderId,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [sessionId]);
  }

  Future<int> createChatSessionInFolder(int folderId, {String? password}) async {
    Database db = await database;
    int sessionId = DateTime.now().millisecondsSinceEpoch;
    await db.insert('chat_sessions', {
      'id': sessionId,
      'folder_id': folderId,
      'password': password,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
    return sessionId;
  }

  // Archive methods
  Future<void> archiveChatSession(int sessionId) async {
    Database db = await database;
    await db.update('chat_sessions', {
      'is_archived': 1,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [sessionId]);
  }

  Future<void> unarchiveChatSession(int sessionId) async {
    Database db = await database;
    await db.update('chat_sessions', {
      'is_archived': 0,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [sessionId]);
  }

  Future<List<Map<String, dynamic>>> getArchivedChatSessions() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT 
        cs.id as chat_session_id,
        cs.custom_name,
        cs.is_deleted,
        cs.folder_id,
        cs.created_at,
        cs.updated_at,
        MAX(c.timestamp) as last_message_time,
        COUNT(c.id) as message_count
      FROM chat_sessions cs
      LEFT JOIN chats c ON cs.id = c.chat_session_id
      WHERE cs.is_archived = 1 AND cs.is_deleted = 0
      GROUP BY cs.id
      ORDER BY last_message_time DESC
    ''');
  }

  Future<void> archiveFolder(int folderId) async {
    Database db = await database;
    await db.update('folders', {
      'is_archived': 1,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [folderId]);
  }

  // Password management methods
  Future<void> setMasterPassword(String password) async {
    Database db = await database;
    var existing = await db.query('password_manager', limit: 1);
    if (existing.isEmpty) {
      await db.insert('password_manager', {
        'master_password': password,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.update('password_manager', {'master_password': password}, where: 'id = ?', whereArgs: [existing.first['id']]);
    }
  }

  Future<String?> getMasterPassword() async {
    Database db = await database;
    var result = await db.query('password_manager', limit: 1);
    if (result.isNotEmpty) {
      return result.first['master_password'] as String?;
    }
    return null;
  }

  Future<void> resetMasterPassword() async {
    Database db = await database;
    await db.delete('password_manager');
    // Also remove all session and folder passwords
    await db.update('chat_sessions', {'password': null});
    await db.update('folders', {'password': null});
  }

  Future<void> setChatSessionPassword(int sessionId, String? password) async {
    Database db = await database;
    await db.update('chat_sessions', {
      'password': password,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [sessionId]);
  }

  Future<bool> verifyChatSessionPassword(int sessionId, String password) async {
    Database db = await database;
    var result = await db.query('chat_sessions', where: 'id = ? AND password = ?', whereArgs: [sessionId, password], limit: 1);
    return result.isNotEmpty;
  }

  Future<bool> isChatSessionLocked(int sessionId) async {
    Database db = await database;
    var result = await db.query('chat_sessions', where: 'id = ?', whereArgs: [sessionId], limit: 1);
    if (result.isNotEmpty) {
      return result.first['password'] != null && (result.first['password'] as String).isNotEmpty;
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> getAllLockedItems() async {
    Database db = await database;
    List<Map<String, dynamic>> lockedItems = [];
    
    // Get locked folders
    var folders = await db.query('folders', where: 'password IS NOT NULL AND password != "" AND is_deleted = 0');
    for (var folder in folders) {
      lockedItems.add({
        'type': 'folder',
        'id': folder['id'],
        'name': folder['name'],
        'password': folder['password'],
      });
    }
    
    // Get locked chat sessions
    var sessions = await db.query('chat_sessions', where: 'password IS NOT NULL AND password != "" AND is_deleted = 0');
    for (var session in sessions) {
      String name = await getChatSessionName(session['id'] as int);
      lockedItems.add({
        'type': 'session',
        'id': session['id'],
        'name': name,
        'password': session['password'],
      });
    }
    
    return lockedItems;
  }

  // Deleted items tracking
  Future<List<Map<String, dynamic>>> getDeletedItems() async {
    Database db = await database;
    return await db.query('deleted_items', orderBy: 'deleted_at DESC');
  }

  // Get conversation history for model context
  Future<List<Map<String, String>>> getConversationHistory(int sessionId, {int limit = 10}) async {
    Database db = await database;
    var chats = await db.query(
      'chats',
      where: 'chat_session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp DESC',
      limit: limit * 2,
    );
    
    List<Map<String, String>> history = [];
    for (var chat in chats.reversed) {
      history.add({
        'role': chat['is_user'] == 1 ? 'user' : 'assistant',
        'content': chat['message'] as String,
      });
    }
    return history;
  }
}
