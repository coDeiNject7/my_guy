# MyGuy AI Chat - Complete Testing Checklist

## 📋 **Before You Start Testing**

### Prerequisites:
1. ✅ Run `flutter pub get` (already done)
2. ✅ Database schema updated to v3
3. ✅ All dependencies installed
4. ✅ No compilation errors

### What's Been Implemented:
- ✅ 15 AI Models (1 OpenAI + 14 OpenRouter)
- ✅ New 2-row input UI
- ✅ Model selector dropdown
- ✅ Voice input/output with animation
- ✅ Reasoning display (collapsible)
- ✅ Error handling (all types)
- ✅ Conversation context preservation
- ✅ Token tracking for all models
- ✅ Database persistence

---

## 🧪 **TESTING CHECKLIST**

### **1. BASIC APP LAUNCH** ⭐ (Critical)

**Test 1.1: First Launch**
- [ ] App launches without crash
- [ ] Splash screen appears
- [ ] Shows "MyGuy" logo with animation
- [ ] Transitions to Add Key screen (if no key)
- [ ] Transitions to Chat screen (if key exists)

**Expected Result:** Smooth launch with proper navigation

---

### **2. API KEY MANAGEMENT** ⭐ (Critical)

**Test 2.1: Add OpenAI Key**
- [ ] Navigate to Add Key screen
- [ ] Paste OpenAI API key
- [ ] Tap "Save API Key"
- [ ] Key appears in "Active API Key" section
- [ ] Returns to chat screen

**Test 2.2: Get Key Button**
- [ ] Tap "Get API Key from OpenAI"
- [ ] Browser opens (or shows copy URL option)
- [ ] URL is: `https://platform.openai.com/api-keys`

**Expected Result:** Can add and manage OpenAI keys

**Known Limitation:** OpenRouter key field not yet added (will show dialog but no screen to add it yet)

---

###** 3. NEW INPUT UI** ⭐ (Critical)

**Test 3.1: Visual Inspection**
- [ ] Input area shows as single card
- [ ] Cannot tell there are 2 rows
- [ ] Row 1: Full-width text field
- [ ] Row 2: [+] [🧠] ... [🎤] [⬆️]
- [ ] 3px padding visible
- [ ] Matches app theme colors

**Test 3.2: Input Field**
- [ ] Tap on text field → keyboard appears
- [ ] Type message → text appears
- [ ] Multiline support works
- [ ] Field expands for long text
- [ ] Hint text: "Type your message"

**Test 3.3: Button Icons**
- [ ] + icon (add image) - Shows "coming soon" message
- [ ] 🧠 icon (model) - Shows chip icon with blue background
- [ ] 🎤 icon (mic) - Shows mic_none initially
- [ ] ⬆️ icon (send) - Shows up arrow in gradient circle

**Expected Result:** Professional card design that looks seamless

---

### **4. MODEL SELECTOR** ⭐ (Critical)

**Test 4.1: Open Model Dropdown**
- [ ] Tap model icon (🧠)
- [ ] Dropdown opens
- [ ] Shows 15 models total
- [ ] GPT-4.1 Mini at top with checkmark
- [ ] Each model shows: Name + Provider

**Test 4.2: Models List**
Verify these appear in dropdown:
- [ ] GPT-4.1 Mini (OpenAI)
- [ ] GPT OSS 20B (OpenRouter)
- [ ] Dolphin Mistral 24B Venice (Venice)
- [ ] Mistral Small 3.1 (Mistral)
- [ ] Mistral Small 3.2 (Mistral)
- [ ] Dolphin 3.0 Mistral (Cognitive)
- [ ] DeepSeek R1 Qwen3 (DeepSeek)
- [ ] DeepSeek R1 Llama (DeepSeek)
- [ ] Gemma 3n E4B (Google)
- [ ] Gemma 3 27B (Google)
- [ ] Gemini 2.0 Flash (Google)
- [ ] Llama 3.3 70B (Meta)
- [ ] Qwen 2.5 Coder (Qwen)
- [ ] Qwen 2.5 72B (Qwen)
- [ ] Qwen3 235B (Qwen)

**Test 4.3: Select Different Model**
- [ ] Select "Mistral Small 3.1"
- [ ] Dropdown closes
- [ ] Toast shows: "Model changed to: Mistral Small 3.1"
- [ ] Checkmark moves to new model

**Expected Result:** All 15 models selectable with visual feedback

---

### **5. SENDING MESSAGES** ⭐ (Critical)

**Test 5.1: Basic Message Send (GPT-4.1 Mini)**
- [ ] Type: "Hello, who are you?"
- [ ] Tap send button (⬆️)
- [ ] Message appears with "You:" prefix
- [ ] Loading indicator appears
- [ ] AI response appears
- [ ] Text animates word-by-word
- [ ] Response prefixed with "AI:"
- [ ] Auto-scrolls to bottom

**Test 5.2: Send with Enter Key**
- [ ] Type message
- [ ] Press Enter/Return
- [ ] Message sends same as button tap

**Test 5.3: Empty Message**
- [ ] Try to send empty message
- [ ] Nothing happens (blocked)

**Expected Result:** Messages send and display correctly

---

### **6. MODEL SWITCHING WITH CONTEXT** ⭐ (Critical)

**Test 6.1: Context Preservation**
1. Start with GPT-4.1 Mini:
   - [ ] Ask: "My name is John"
   - [ ] Wait for response

2. Switch to Mistral Small 3.1:
   - [ ] Open model selector
   - [ ] Choose "Mistral Small 3.1"
   - [ ] Ask: "What was the name I just told you?"
   - [ ] Response should mention "John"

**Test 6.2: Multi-Turn Context**
- [ ] Ask: "I live in Paris"
- [ ] Switch model again
- [ ] Ask: "What city did I mention?"
- [ ] Should remember "Paris"

**Expected Result:** Models remember last 10 messages regardless of which model sent them

---

### **7. REASONING DISPLAY** ⭐ (Important)

**Test 7.1: Model with Reasoning**
1. Select "DeepSeek R1 Qwen3":
   - [ ] Ask: "Explain gravity"
   - [ ] Wait for response
   - [ ] Look below AI message
   - [ ] Should see "▶ Reasoning [Tap to view]"

2. Expand Reasoning:
   - [ ] Tap on reasoning widget
   - [ ] Arrow changes to ▼
   - [ ] Gray text appears
   - [ ] Shows model's thought process

3. Collapse Reasoning:
   - [ ] Tap again
   - [ ] Arrow changes back to ▶
   - [ ] Gray text hides

**Test 7.2: Model Without Reasoning**
- [ ] Switch to "Mistral Small 3.1"
- [ ] Ask any question
- [ ] Response has NO reasoning widget
- [ ] Only message bubble appears

**Expected Result:** Reasoning shows for DeepSeek models, hidden for others

---

### **8. ERROR HANDLING** ⭐ (Important)

**Test 8.1: Missing OpenRouter Key**
1. Select OpenRouter model (e.g., "Mistral Small 3.1"):
   - [ ] Send message
   - [ ] Dialog appears: "OpenRouter API Key Required"
   - [ ] Shows buttons: [Later] [Add Key]
   - [ ] Error bubble shows below message
   - [ ] Red icon with error text

2. Click "Later":
   - [ ] Dialog closes
   - [ ] Can continue chatting with GPT-4.1 Mini

3. Try OpenRouter model again:
   - [ ] Same dialog appears

**Test 8.2: Rate Limit Error**
*Note: Hard to test without hitting actual limit*
- If you hit rate limit:
  - [ ] Error bubble shows
  - [ ] Message: "Rate limit exceeded..."
  - [ ] Red color with warning icon

**Test 8.3: Network Error**
*Test with airplane mode:*
- [ ] Turn off internet
- [ ] Send message
- [ ] Error appears
- [ ] Shows network error message
- [ ] Red bubble below

**Expected Result:** All errors handled gracefully with clear messages

---

### **9. VOICE INPUT** ⭐ (Important)

**Test 9.1: Mic Button**
- [ ] Tap mic button (🎤)
- [ ] Permission dialog may appear
- [ ] Grant microphone permission
- [ ] Voice animation overlay appears
- [ ] Shows 3-layer glowing circles
- [ ] Text says "Listening..."

**Test 9.2: Voice Animation**
- [ ] Core circle (innermost) - Solid gold
- [ ] Middle layer - Semi-transparent
- [ ] Outer layer - Light glow
- [ ] 12 particles orbiting
- [ ] Mic icon in center

**Test 9.3: Speak and Send**
1. While mic is active:
   - [ ] Say: "What is AI?"
   - [ ] Text appears in input field as you speak
   - [ ] Animation intensifies with voice volume
   
2. Stop speaking:
   - [ ] After 3 seconds of silence
   - [ ] Message auto-sends
   - [ ] Animation disappears

**Test 9.4: Cancel Voice**
- [ ] Tap mic button
- [ ] Tap "Cancel" button on overlay
- [ ] Animation disappears
- [ ] Returns to normal chat

**Expected Result:** Voice input works with beautiful animation

---

### **10. VOICE OUTPUT (TTS)** ⭐ (Important)

**Test 10.1: Waiting Phrase**
- [ ] Send message with voice or text
- [ ] Hear random waiting phrase like:
  - "Let me think about that..."
  - "Processing your request..."
  - "Just a moment..."

**Test 10.2: Response Announcement**
- [ ] After AI responds
- [ ] Hear announcement like:
  - "I've got your answer. Here it is:"
  - "Here's what I found:"
  
**Test 10.3: Read Response**
- [ ] After announcement
- [ ] AI response is read aloud
- [ ] Markdown symbols stripped
- [ ] Clear voice output

**Expected Result:** Full voice conversation experience

---

### **11. CHAT SESSIONS** (Important)

**Test 11.1: New Chat**
- [ ] Tap "+ " icon in app bar
- [ ] Current chat clears
- [ ] Shows empty chat screen
- [ ] Send message → creates new session

**Test 11.2: Drawer Navigation**
- [ ] Swipe right or tap menu
- [ ] Drawer opens
- [ ] Shows "Recent Chats" section
- [ ] Lists all chat sessions
- [ ] Current session highlighted in gold

**Test 11.3: Switch Sessions**
- [ ] Tap different chat in drawer
- [ ] Screen transitions
- [ ] Shows that chat's messages
- [ ] Can continue conversation

**Test 11.4: Rename Chat**
- [ ] Long press on chat in drawer
- [ ] Menu expands showing [Rename] [Delete]
- [ ] Tap "Rename"
- [ ] Enter new name
- [ ] Tap "Rename" button
- [ ] Name updates in drawer

**Test 11.5: Delete Chat**
- [ ] Long press on chat
- [ ] Tap "Delete"
- [ ] Confirmation dialog appears
- [ ] Confirm deletion
- [ ] Chat disappears from drawer

**Expected Result:** Full chat session management

---

### **12. TOKEN TRACKING** (Important)

**Test 12.1: View Token Usage**
- [ ] Open drawer
- [ ] Tap "Token Usage"
- [ ] Screen shows API keys
- [ ] Shows token statistics
- [ ] Input tokens, Output tokens, Total

**Test 12.2: Multiple Models Tracking**
- [ ] Send messages with different models
- [ ] Go to Token Usage screen
- [ ] All models tracked separately
- [ ] Model names saved with tokens

**Test 12.3: Date Filters**
- [ ] Tap calendar icon
- [ ] Select different date
- [ ] Token usage updates for that date
- [ ] Shows daily statistics

**Expected Result:** Comprehensive token analytics

---

### **13. IMAGE PICKER** (UI Only)

**Test 13.1: Image Button**
- [ ] Tap + icon (add image)
- [ ] Toast shows: "Image selection coming soon!"
- [ ] No crash
- [ ] Can continue chatting

**Expected Result:** Placeholder works, feature deferred

---

### **14. COPY MESSAGE** (Minor)

**Test 14.1: Copy User Message**
- [ ] Find your message in chat
- [ ] Look for copy icon (📋) below it
- [ ] Tap copy icon
- [ ] Toast: "Message copied!"
- [ ] Paste elsewhere → text appears

**Expected Result:** Messages can be copied

---

### **15. AUTO-SCROLL** (Minor)

**Test 15.1: Normal Auto-scroll**
- [ ] Send multiple messages
- [ ] Chat auto-scrolls to bottom
- [ ] Always shows latest message

**Test 15.2: User Scroll Disable**
- [ ] Have many messages
- [ ] Scroll up manually
- [ ] Send new message
- [ ] Floating down arrow appears at bottom
- [ ] Tap down arrow → scrolls to bottom

**Expected Result:** Smart auto-scroll behavior

---

### **16. DATABASE PERSISTENCE** ⭐ (Critical)

**Test 16.1: Close and Reopen**
1. Send several messages
2. Close app completely
3. Reopen app
   - [ ] Chat history preserved
   - [ ] All messages visible
   - [ ] Reasoning saved
   - [ ] Model names saved

**Test 16.2: Multiple Sessions Persist**
- [ ] Create 3 different chats
- [ ] Close app
- [ ] Reopen
- [ ] All 3 chats in drawer
- [ ] Can open each one
- [ ] Messages intact

**Expected Result:** Nothing is lost on app close

---

### **17. NAVIGATION** (Important)

**Test 17.1: Drawer Menu**
- [ ] Swipe right from left edge
- [ ] Drawer opens
- [ ] Shows: Add API Key, Token Usage, Recent Chats
- [ ] Clean professional look

**Test 17.2: Screen Transitions**
- [ ] All transitions smooth
- [ ] Fade effects work
- [ ] No jerky movements
- [ ] Back button works everywhere

**Expected Result:** Smooth navigation throughout

---

### **18. THEME & DESIGN** (Important)

**Test 18.1: Visual Consistency**
- [ ] Dark theme throughout
- [ ] Gold accents consistent
- [ ] Gradient backgrounds smooth
- [ ] Professional look

**Test 18.2: Animations**
- [ ] Shimmer effects on cards
- [ ] Loading dots animate
- [ ] Voice animation smooth
- [ ] Border animations on input

**Test 18.3: Responsive**
- [ ] Keyboard doesn't hide messages
- [ ] Rotate device (if mobile) → layouts adapt
- [ ] No UI breaks on different screens

**Expected Result:** Beautiful, consistent design

---

## 🐛 **KNOWN ISSUES TO WATCH FOR**

### Expected Limitations:
1. **OpenRouter Key Field Not Added Yet**
   - Dialog shows but can't add key from it
   - Will need to be added manually in future
   
2. **Rate Limit Timer Not Displayed**
   - Time saved to DB but no visual countdown yet
   
3. **No Folder System Yet**
   - All chats in main drawer
   - Folder feature deferred

4. **No Archive System Yet**
   - Can only delete, not archive
   - Feature deferred

5. **No Password Management Yet**
   - No way to lock folders/sessions
   - Feature deferred

### Bugs to Report:
- [ ] Any crashes (note what you were doing)
- [ ] UI elements overlapping
- [ ] Messages not appearing
- [ ] Voice not working
- [ ] Models not switching
- [ ] Context not preserved
- [ ] Reasoning not showing
- [ ] Errors not displayed properly
- [ ] Database not persisting
- [ ] Navigation broken

---

## 📊 **TESTING PRIORITY**

### Must Test (Do First):
1. ✅ App Launch
2. ✅ API Key Management
3. ✅ Sending Messages
4. ✅ Model Switching
5. ✅ Error Handling
6. ✅ Database Persistence

### Should Test (Do Second):
7. ✅ Voice Input/Output
8. ✅ Reasoning Display
9. ✅ Chat Sessions
10. ✅ Token Tracking

### Nice to Test (Do Last):
11. ✅ Copy Messages
12. ✅ Auto-scroll
13. ✅ Theme & Design
14. ✅ All Animations

---

## ✅ **SUCCESS CRITERIA**

### Core Features Working:
- [ ] Can send messages and get responses
- [ ] All 15 models available
- [ ] Model switching preserves context
- [ ] Errors handled gracefully
- [ ] Voice input/output functional
- [ ] Reasoning displays for supported models
- [ ] Database persists everything
- [ ] UI is professional and smooth

### User Experience:
- [ ] No crashes
- [ ] Smooth animations
- [ ] Clear error messages
- [ ] Intuitive navigation
- [ ] Fast response times

---

## 📝 **TESTING NOTES TEMPLATE**

Use this format to report issues:

```
**Issue:** [Brief description]
**Steps to Reproduce:**
1. 
2. 
3. 

**Expected:** [What should happen]
**Actual:** [What actually happened]
**Model Used:** [Which AI model]
**Screenshot:** [If relevant]
```

---

## 🎯 **QUICK TEST FLOW** (15 minutes)

If short on time, do this:

1. **Launch Test** (2 min)
   - Open app → Add key → Send message

2. **Model Test** (3 min)
   - Switch to 3 different models
   - Send one message each

3. **Voice Test** (3 min)
   - Tap mic → Speak → Check response

4. **Reasoning Test** (2 min)
   - Use DeepSeek model
   - Expand reasoning widget

5. **Error Test** (2 min)
   - Try OpenRouter without key
   - Check error displays

6. **Persistence Test** (3 min)
   - Close and reopen app
   - Verify chat history intact

---

## 🚀 **READY TO TEST!**

Start with the "Must Test" section and work your way down. Report any issues you find using the template above.

**Good luck! Your testing will help ensure this is production-ready.** 🎉
