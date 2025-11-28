# MyGuy AI Chat - Project Documentation

## Project Overview

MyGuy is a Flutter application for chatting with OpenAI's GPT models, featuring local database storage for chats, API keys, and token usage tracking. The app provides a rich chat interface with markdown support, API key management, token analytics, and chat session persistence.

### Key Features
- **Chat Interface**: User messages on the right with blue background, AI responses on the left with grey background and markdown rendering
- **API Key Management**: Dynamic API key switching with persistence in local database
- **Token Tracking**: Monitor input and output tokens per API key with historical data
- **Chat Sessions**: Create, rename, and delete chat sessions with persistent storage
- **Local Database**: All data stored locally using SQLite
- **Rich UI**: Animated splash screen, gradient backgrounds, shimmer effects, and smooth animations
- **Code Block Support**: AI responses include syntax highlighting and copy functionality for code blocks
- **Word-by-Word Display**: AI responses appear word-by-word like handwriting
- **Swipe Gestures**: Swipe from left to open the navigation drawer

### Project Architecture
The application follows a clean architecture pattern with:
- Data layer: DatabaseHelper managing SQLite operations
- Service layer: OpenAIService handling API calls to OpenAI
- UI layer: Flutter widgets with a custom theme system

## File Structure

```
my_guy/
├── android/                # Android platform code
├── ios/                    # iOS platform code
├── lib/                    # Main Dart source code
│   ├── database_helper.dart    # SQLite database operations
│   ├── openai_service.dart     # OpenAI API integration
│   ├── add_key_screen.dart     # API key management UI
│   ├── used_tokens_screen.dart # Token usage analytics UI
│   ├── theme/app_theme.dart    # App theming and colors
│   ├── widgets/                # Custom UI widgets
│   │   └── gradient_widgets.dart
│   └── main.dart               # Main entry point
├── assets/                 # Static assets (images, icons)
├── test/                   # Unit and integration tests
└── pubspec.yaml            # Project dependencies and configuration
```

## Core Components

### Database Schema
- **keys**: Stores API keys with current flag and creation timestamp
- **chats**: Stores messages with key_id, user/AI flag, timestamp, and chat_session_id
- **tokens**: Stores token usage per key with timestamps
- **chat_sessions**: Stores chat session metadata with custom names and deletion status

### Main Files Overview

#### main.dart
Contains the main app structure including:
- Splash screen with animations
- ChatScreen with message history and input field
- Drawer navigation with API key management and token analytics
- Message display with gradient bubbles and markdown support

#### database_helper.dart
Handles all SQLite operations including:
- Database initialization and migration
- Key management functions
- Chat session creation and management
- Token tracking and analytics

#### openai_service.dart
Manages OpenAI API communication:
- Sends messages to GPT models (currently using gpt-4o-mini)
- Processes response and token usage data
- Handles API errors and logging

## Building and Running

### Prerequisites
- Flutter SDK (version 3.9.2 or later)
- OpenAI API key

### Setup Instructions
1. Clone the repository or extract the project files
2. Navigate to the project directory
3. Run `flutter pub get` to install dependencies
4. Add your OpenAI API key in the app's API Key section

### Running the App
```bash
# For development
flutter run

# For a specific platform
flutter run -d android
flutter run -d ios
flutter run -d linux  # Desktop support included

# For release builds
flutter build apk
flutter build ios
flutter build linux
```

### Dependencies
Key dependencies include:
- `http`: For API calls to OpenAI
- `sqflite`: For local SQLite database
- `flutter_markdown`: For rendering markdown in AI responses
- `flutter_highlight`: For syntax highlighting in code blocks
- `path`: For file system path operations
- `shared_preferences`: For additional local storage needs
- `url_launcher`: For opening external URLs

## Development Conventions

### UI/UX Guidelines
- Use gradient backgrounds for visual appeal
- Implement shimmer effects for loading states
- Follow dark theme design with accent colors
- Ensure smooth animations and transitions
- Responsive design for different screen sizes

### Code Style
- Follow Dart/Flutter naming conventions
- Use meaningful variable and function names
- Implement error handling for API calls
- Include logging for debugging purposes
- Write modular, reusable widgets

### Database Operations
- Use async/await for database operations
- Handle database migrations appropriately
- Include proper error handling for database operations
- Validate data before inserting into database

## Key UI Components

### Gradient Widgets
Custom widgets for consistent design:
- GradientBackground: Animated background with particles
- GradientCard: Card with gradient and shadow effects
- ShimmerWidget: Animated shimmer effect for loading
- GlowingIcon: Icons with glowing animation
- GradientMessageBubble: Styled message bubbles for chat

### Theme System
The app uses a consistent dark theme with:
- Primary dark colors: Deep space theme with warm accents
- Accent colors: Warm gold/orange theme
- Text colors: High contrast for readability
- Custom gradients for UI elements

## Testing

While not explicitly shown in the current codebase, testing should follow Flutter best practices:
- Unit tests for business logic (in `test/` directory)
- Widget tests for UI components
- Integration tests for end-to-end functionality

## Analytics and Token Tracking

The app provides comprehensive token usage analytics:
- Track input and output tokens per API key
- Daily and hourly usage statistics
- Total message count tracking
- Historical data for API key usage
- Chat session statistics

## Security Considerations

- API keys are stored locally in the database and not exposed in code
- Proper input validation and sanitization
- Secure communication with OpenAI API via HTTPS
- No sensitive data stored in plain text

## Performance Optimizations

- Lazy loading of chat messages
- Efficient scrolling with user behavior detection
- Auto-scroll management during typing
- Memory-efficient message display
- Caching of UI elements where appropriate

## Platform Support

The app supports multiple platforms:
- Android
- iOS
- Desktop (Windows, macOS, Linux) with sqflite FFI for database support