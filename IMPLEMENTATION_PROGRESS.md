# MyGuy AI Chat - Implementation Progress

## ✅ Completed (Phase 1)

### 1. Dependencies Added
- `speech_to_text: ^7.0.0` - Speech recognition
- `flutter_tts: ^4.2.0` - Text-to-speech
- `permission_handler: ^11.3.1` - Microphone permissions
- `image_picker: ^1.1.2` - Image selection (UI placeholder)

### 2. Database Schema Updated (v3)
**New Tables:**
- `folders` - Folder management with passwords
- `deleted_items` - Track deleted folders/sessions
- `password_manager` - Master password storage

**Updated Tables:**
- `keys` - Added `key_type` (openai/openrouter), `rate_limit_reset`
- `chats` - Added `reasoning`, `model_name`
- `tokens` - Added `model_name`
- `chat_sessions` - Added `is_archived`, `folder_id`, `password`

**New Database Methods:**
- `insertKey()` - Now supports key types
- `getOpenAIKey()`, `getOpenRouterKey()` - Separate key retrieval
- `updateRateLimit()`, `getRateLimitReset()` - Rate limit tracking
- `insertChat()` - Now saves reasoning and model name
- `insertTokens()` - Tracks model for token usage
- **Folder CRUD:** `createFolder()`, `getAllFolders()`, `updateFolder()`, `deleteFolder()`, `setFolderPassword()`, `verifyFolderPassword()`, `isFolderLocked()`, `getFolderStats()`
- **Folder Chat Sessions:** `getChatSessionsInFolder()`, `moveChatSessionToFolder()`, `createChatSessionInFolder()`
- **Archive:** `archiveChatSession()`, `unarchiveChatSession()`, `getArchivedChatSessions()`, `archiveFolder()`
- **Password Management:** `setMasterPassword()`, `getMasterPassword()`, `setChatSessionPassword()`, `verifyChatSessionPassword()`, `isChatSessionLocked()`, `getAllLockedItems()`
- **Tracking:** `getDeletedItems()`, `getConversationHistory()`

### 3. AI Service Created (`lib/services/ai_service.dart`)
**Features:**
- Multi-model support (OpenAI + 14 OpenRouter models)
- Automatic routing based on model type
- Conversation history support for context
- Reasoning extraction from responses
- Rate limit error handling
- Error reporting with codes

**Supported Models:**
1. GPT-4.1 Mini (OpenAI)
2. GPT OSS 20B (OpenRouter)
3. Dolphin Mistral 24B Venice (OpenRouter)
4. Mistral Small 3.1 & 3.2 (OpenRouter)
5. Dolphin 3.0 Mistral (OpenRouter)
6. DeepSeek R1 models (OpenRouter)
7. Google Gemma 3n & 3-27b (OpenRouter)
8. Google Gemini 2.0 Flash (OpenRouter)
9. Meta Llama 3.3 70B (OpenRouter)
10. Qwen 2.5 Coder & 72B (OpenRouter)
11. Qwen3 235B (OpenRouter)

### 4. Voice Service Created (`lib/services/voice_service.dart`)
**Features:**
- Speech-to-text with sound level detection
- Text-to-speech with markdown cleaning
- Permission handling
- Random waiting/response phrases
- Configurable speech rate and pitch

### 5. Voice Animation Created (`lib/widgets/voice_animation.dart`)
**Features:**
- 3-layer circular animation (Sand/Sand Dust/Dust)
- Sound-reactive sizing and glow
- Rotating particles
- Professional overlay UI with cancel button
- Smooth animations using multiple controllers

---

## 📋 Next Steps (Phase 2 - In Progress)

### Priority 1: UI Updates
- [ ] Redesign input section (2-row card layout)
- [ ] Add model selector dropdown
- [ ] Add mic button with voice integration
- [ ] Add image picker button (UI only)
- [ ] Update send button to up arrow

### Priority 2: Screens to Create/Update
- [ ] Update `add_key_screen.dart` - Add OpenRouter key field, rate limit timer
- [ ] Create `folders_screen.dart` - Folder management
- [ ] Create `folder_detail_screen.dart` - Chat sessions in folder
- [ ] Create `password_manager_screen.dart` - Password management (root: itsme7)
- [ ] Create `archive_screen.dart` - Archived items
- [ ] Update `used_tokens_screen.dart` - Rename, add deleted items tracking

### Priority 3: Main Chat Screen Updates
- [ ] Integrate AI service with model selection
- [ ] Add reasoning display (collapsible)
- [ ] Integrate voice service
- [ ] Add voice animation overlay
- [ ] Handle model switching mid-conversation
- [ ] Display API errors
- [ ] Update message display for reasoning

### Priority 4: Navigation Updates
- [ ] Add Folders tab to drawer
- [ ] Add Archive tab to drawer
- [ ] Add Passwords option in menu
- [ ] Update drawer navigation logic

---

## 🎯 Implementation Order (Recommended)

### Session 2: Input UI & Model Selection
1. Update input section in `main.dart`
2. Add model selector dropdown
3. Integrate AI service into ChatScreen
4. Test multi-model switching

### Session 3: Voice Features
1. Integrate voice service into ChatScreen
2. Add mic button functionality
3. Test voice input/output
4. Add voice animation overlay

### Session 4: Folder System
1. Create folders_screen.dart
2. Create folder_detail_screen.dart
3. Add folder navigation to drawer
4. Test folder CRUD operations

### Session 5: Password & Security
1. Create password_manager_screen.dart
2. Implement lock/unlock for folders
3. Implement lock/unlock for sessions
4. Add root password reset flow

### Session 6: Archive & Analytics
1. Create archive_screen.dart
2. Update used_tokens_screen.dart (rename to analytics)
3. Add archive functionality
4. Display deleted items tracking

### Session 7: API Key Management
1. Update add_key_screen.dart
2. Add OpenRouter key field
3. Add rate limit timer
4. Handle missing key prompts

### Session 8: Reasoning Display
1. Add reasoning widget to chat
2. Make collapsible with down arrow
3. Display in gray color
4. Test with reasoning models

### Session 9: Polish & Testing
1. Error handling for all API calls
2. Test all navigation flows
3. Test database persistence
4. Handle edge cases

---

## 📁 File Structure

```
lib/
├── services/
│   ├── ai_service.dart ✅
│   └── voice_service.dart ✅
├── widgets/
│   ├── voice_animation.dart ✅
│   └── gradient_widgets.dart (existing)
├── screens/
│   ├── main.dart (needs major updates)
│   ├── add_key_screen.dart (needs updates)
│   ├── used_tokens_screen.dart (needs rename & updates)
│   ├── folders_screen.dart (to create)
│   ├── folder_detail_screen.dart (to create)
│   ├── password_manager_screen.dart (to create)
│   └── archive_screen.dart (to create)
├── database_helper.dart ✅
├── openai_service.dart (legacy, can be removed)
└── theme/
    └── app_theme.dart (existing)
```

---

## 🔧 Key Integration Points

### 1. ChatScreen State Variables to Add
```dart
String _selectedModel = 'gpt-4o-mini';
AIService? _aiService;
VoiceService? _voiceService;
bool _isVoiceMode = false;
double _soundLevel = 0.0;
Map<int, bool> _expandedReasoning = {};
```

### 2. API Call Flow
```dart
// Get keys
String? openaiKey = await _dbHelper.getOpenAIKey();
String? openrouterKey = await _dbHelper.getOpenRouterKey();

// Initialize AI service
_aiService = AIService(openaiKey!, openrouterKey: openrouterKey);

// Get conversation history
List<Map<String, String>> history = await _dbHelper.getConversationHistory(sessionId);

// Send message
var response = await _aiService!.sendMessage(
  message,
  _selectedModel,
  conversationHistory: history,
);

// Save with reasoning and model
await _dbHelper.insertChat(
  keyId,
  response['reply'],
  false,
  sessionId,
  reasoning: response['reasoning'],
  modelName: _selectedModel,
);
```

### 3. Voice Flow
```dart
// Start listening
await _voiceService.startListening(
  onResult: (text) => setState(() => _controller.text = text),
  onSoundLevel: (level) => setState(() => _soundLevel = level),
);

// Speak waiting phrase
await _voiceService.speakWaitingPhrase();

// Speak response
await _voiceService.speakResponseReady();
await _voiceService.speak(response);
```

---

## ⚠️ Important Notes

1. **Database Migration:** Existing users will auto-upgrade to v3 schema
2. **Backward Compatibility:** Old chats work with new schema (nulls allowed)
3. **Root Password:** Hard-coded as `itsme7` in password manager
4. **Rate Limit:** Stored as ISO timestamp string in database
5. **Model Names:** Stored with each message for analytics
6. **Reasoning:** Optional field, only populated by specific models

---

## 🧪 Testing Checklist

- [ ] Database upgrade from v2 to v3
- [ ] Multi-model API calls
- [ ] Voice input/output
- [ ] Folder CRUD operations
- [ ] Password lock/unlock
- [ ] Archive/unarchive
- [ ] Rate limit handling
- [ ] Model switching mid-conversation
- [ ] App reinstall (db persistence)
- [ ] Missing API key handling
- [ ] Error display
- [ ] Reasoning collapse/expand

---

## 📊 Progress: 40% Complete

**Completed:** Database, Services, Voice Animation
**Next:** UI Updates, Screen Creation, Integration
**Remaining:** Testing, Polish, Edge Cases
