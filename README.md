# Chat AI App

A Flutter application for chatting with OpenAI's GPT models, featuring local database storage for chats, API keys, and token usage tracking.

## Features

- **Chat Interface**: User messages on the right, AI responses on the left with markdown rendering.
- **API Key Management**: Dynamic API key switching with persistence.
- **Token Tracking**: Monitor input and output tokens per API key.
- **Chat Sessions**: Create, rename, and delete chat sessions.
- **Local Database**: All data stored locally using SQLite.

## Recent Changes

### UI Improvements
- User messages are now displayed on the right side with blue background.
- AI responses are displayed on the left with grey background and support markdown formatting (code blocks, bold, italic, etc.).
- Removed the right three dots icon from the app bar.
- Fixed drawer overlay issue so input field and send button do not appear behind the drawer.
- Changed the three dots icon on the top left to vertical.
- Moved the "Create New Chat" button to the top right next to the title as a chat icon.
- Removed the "Create New Chat" button from the bottom of the screen.
- Modified the input field to have a box with rounded corners and thin gray border.
- Changed the send button to have a round white background with black icon.
- Changed the drawer background color to #5C3E94.
- Renamed "Used Tokens" to "Tokens Usage" in the drawer menu.
- Added swipe gesture to open drawer from left to right with smooth transition.
- Decreased the height of the drawer header.
- Changed app display name to "MyGuy" on mobile devices.
- Added copy icon for code blocks in AI responses to copy code to clipboard.
- Changed user message bubble color to #F5F5F0.
- Removed bubble for AI responses, added background only for code blocks.
- Added copy icon below every user message to copy user message to clipboard.
- Implemented auto-scroll to bottom when AI response starts.
- Changed the top right chat icon to chat_bubble_outline.
- Changed code block background to gray in AI responses.
- Changed top right chat icon to add_comment (+ chat icon).
- Added different background color for the top bar (grey[900]).
- Implemented word-by-word appearance for AI responses.
- Added waiting animation (CircularProgressIndicator) for AI response.
- Fixed RangeError in substring for short messages.
- Increased speed of word-by-word display to 50ms per word.
- Changed loading indicator to white.
- Changed drawer color to 19183B.
- Added haptic feedback (light) to first 5 words of AI response.
- Added space between first user message and top bar.
- Added autofocus to input field.
- Unfocus input field when drawer is swiped open.

### API Key Management
- API keys are now stored in a local database instead of SharedPreferences.
- On first launch, users are prompted to add an API key.
- The "Used Tokens & Chats" screen shows current key and recent keys with token usage.

### Chat Management
- Chat sessions are stored in the database.
- Users can create new chat sessions.
- All chats are listed in the "Used Tokens & Chats" screen under the "Chat Sessions" section.
- Long press on a chat session to rename or delete it.
- Chat names are derived from the first user message or can be custom renamed.

### Database Schema
- **keys**: Stores API keys with current flag.
- **chats**: Stores messages with session ID.
- **tokens**: Stores token usage per key.

## Dependencies
- flutter_markdown: For rendering markdown in AI responses.
- sqflite: For local database.
- shared_preferences: For storing custom chat names.
- http: For API calls.

## Setup
1. Add your OpenAI API key in the app.
2. Run the app and start chatting.

## Usage
- Tap the menu icon to access settings.
- Add or switch API keys in the "Add Key" section.
- View token usage and manage chats in "Used Tokens & Chats".
- Long press on chat sessions for CRUD operations.
