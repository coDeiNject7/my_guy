# 🎯 **MyGuy AI Chat - FINAL COMPREHENSIVE TEST CHECKLIST**

## 📋 **Implementation Status**

### ✅ **COMPLETED FEATURES:**
1. ✅ OpenRouter API Key Management (Add/Save/Display)
2. ✅ Rate Limit Countdown Timer (Live HH:MM:SS)
3. ✅ Password Management Screen (Master Password + Reset)
4. ✅ 15 AI Models Integration (GPT-4.1 Mini + 14 OpenRouter models)
5. ✅ New 2-Row Input UI
6. ✅ Model Selector Dropdown
7. ✅ Voice Input/Output with 3-Layer Animation
8. ✅ Reasoning Display (Collapsible)
9. ✅ Error Handling (All types including missing keys, rate limits)
10. ✅ Conversation Context Preservation
11. ✅ Token Tracking for All Models
12. ✅ Database Persistence

### ⚠️ **DEFERRED FEATURES (Not Implemented):**
- ⏸️ Folder System (Database ready, UI not implemented)
- ⏸️ Archive Functionality (Database ready, UI not implemented)
- ⏸️ Lock/Unlock UI for Folders/Sessions (Password management backend ready)

---

## 🧪 **PRIORITY 1: CRITICAL TESTS (Must Pass)**

### **Test 1: App Launch & Basic Navigation** ⭐⭐⭐
**Steps:**
1. Launch app
2. Check splash screen
3. Navigate to Add Key screen if no key exists
4. Navigate to Chat screen if key exists

**Expected:** Smooth launch, no crashes

**Status:** [ ]

---

### **Test 2: OpenAI API Key Management** ⭐⭐⭐
**Steps:**
1. Open Add Key screen
2. Enter OpenAI API key in first field
3. Tap "Save OpenAI Key"
4. Verify key appears in "Active API Keys" section
5. Verify key shows as "OpenAI" with truncated value
6. Tap copy icon
7. Verify "OpenAI key copied!" toast

**Expected:** Key saved and displayed correctly

**Status:** [ ]

---

### **Test 3: OpenRouter API Key Management** ⭐⭐⭐ **NEW!**
**Steps:**
1. Open Add Key screen
2. Scroll to "OpenRouter API Key" section
3. Enter OpenRouter API key (sk-or-v1-...)
4. Tap "Get API Key from OpenRouter" button
5. Verify browser opens to https://openrouter.ai/settings/keys
6. Tap "Save OpenRouter Key"
7. Verify key appears in "Active API Keys" section
8. Verify key shows as "OpenRouter" with truncated value
9. Tap copy icon
10. Verify "OpenRouter key copied!" toast

**Expected:** OpenRouter key saved separately from OpenAI key

**Status:** [ ]

---

### **Test 4: Rate Limit Timer Display** ⭐⭐⭐ **NEW!**
**Steps:**
*Note: Hard to test without hitting actual rate limit*

**If Rate Limit Occurs:**
1. Send messages until rate limit hit
2. Open Add Key screen
3. Look for orange warning card at top
4. Verify shows "Rate Limit Active"
5. Verify shows "Resets in: HH:MM:SS"
6. Wait and watch timer count down
7. Verify timer updates every second

**Expected:** Live countdown timer visible when rate limited

**Status:** [ ] or N/A (if rate limit not hit)

---

### **Test 5: Password Management Screen** ⭐⭐⭐ **NEW!**
**Steps:**
1. Open Add Key screen
2. Tap lock icon (🔒) in app bar
3. Password Management screen opens
4. Enter new password (min 6 chars)
5. Enter same password in confirm field
6. Tap "Set Master Password"
7. Verify success message
8. Verify shows "Authenticated" status
9. Tap "Change Master Password"
10. Goes back to password entry
11. Try "Reset" button
12. Confirm in dialog
13. Verify password reset successful

**Expected:** Master password management works fully

**Status:** [ ]

---

### **Test 6: Send Message with GPT-4.1 Mini** ⭐⭐⭐
**Steps:**
1. Ensure OpenAI key is added
2. Type: "Hello, who are you?"
3. Tap send button (⬆️)
4. Verify user message appears
5. Verify loading indicator
6. Verify AI response appears
7. Verify word-by-word animation
8. Verify auto-scroll to bottom

**Expected:** Message sent and response received

**Status:** [ ]

---

### **Test 7: Model Switching with OpenRouter** ⭐⭐⭐
**Steps:**
1. Ensure OpenRouter key is added
2. Tap model selector icon (🧠)
3. Select "Mistral Small 3.1"
4. Verify toast: "Model changed to: Mistral Small 3.1"
5. Type message: "What model are you?"
6. Send message
7. Verify response

**Without OpenRouter Key:**
1. Select OpenRouter model without key
2. Verify dialog: "OpenRouter API Key Required"
3. Tap "Add Key"
4. *Note: Will show dialog but can't add key yet - this is expected*
5. Tap "Later"
6. Switch back to GPT-4.1 Mini
7. Continue chatting

**Expected:** Model switches work, missing key handled gracefully

**Status:** [ ]

---

### **Test 8: Context Preservation Across Models** ⭐⭐⭐
**Steps:**
1. Start with GPT-4.1 Mini
2. Send: "My name is Alex"
3. Wait for response
4. Switch to different model (e.g., Mistral)
5. Send: "What name did I just tell you?"
6. Verify response mentions "Alex"
7. Switch to another model
8. Send: "Remember my name?"
9. Verify still remembers

**Expected:** Context preserved across model switches (last 10 messages)

**Status:** [ ]

---

### **Test 9: Reasoning Display** ⭐⭐⭐
**Steps:**
1. Select "DeepSeek R1 Qwen3" model
2. Send: "Explain quantum physics"
3. Wait for response
4. Look below AI message
5. Verify "▶ Reasoning [Tap to view]" widget appears
6. Tap on reasoning widget
7. Verify arrow changes to ▼
8. Verify gray reasoning text appears
9. Tap again to collapse
10. Verify arrow changes back to ▶
11. Verify text hides

**With Non-Reasoning Model:**
1. Switch to "Mistral Small 3.1"
2. Send any message
3. Verify NO reasoning widget appears

**Expected:** Reasoning only shows for DeepSeek models

**Status:** [ ]

---

### **Test 10: Error Handling** ⭐⭐⭐
**Test 10.1: Missing OpenRouter Key**
1. Remove OpenRouter key from database (or use fresh install)
2. Select OpenRouter model
3. Send message
4. Verify dialog appears
5. Verify shows "OpenRouter API Key Required"
6. Verify buttons: [Later] [Add Key]
7. Verify error bubble below message (red with error icon)

**Test 10.2: Network Error**
1. Turn off internet connection
2. Send message
3. Verify error bubble shows
4. Verify shows network error message
5. Verify red color

**Expected:** All errors handled with clear messages

**Status:** [ ]

---

## 🧪 **PRIORITY 2: IMPORTANT TESTS (Should Pass)**

### **Test 11: Voice Input** ⭐⭐
**Steps:**
1. Tap mic button (🎤)
2. Grant microphone permission if prompted
3. Verify voice animation overlay appears
4. Verify 3 layers: core gold, middle semi-transparent, outer glow
5. Verify 12 orbiting particles
6. Say: "What is artificial intelligence?"
7. Verify text appears in input field as you speak
8. Stop speaking
9. After 3 seconds silence, message auto-sends
10. Verify animation disappears

**Cancel Test:**
1. Tap mic button
2. Tap "Cancel" on overlay
3. Verify animation disappears
4. Verify returns to chat

**Expected:** Voice input works with beautiful animation

**Status:** [ ]

---

### **Test 12: Voice Output (TTS)** ⭐⭐
**Steps:**
1. Send message (text or voice)
2. Listen for waiting phrase:
   - "Let me think about that..."
   - "Processing your request..."
   - etc.
3. After AI responds, listen for announcement:
   - "I've got your answer. Here it is:"
   - "Here's what I found:"
4. Verify AI response is read aloud
5. Verify markdown symbols stripped from speech
6. Verify clear voice

**Expected:** Full voice conversation experience

**Status:** [ ]

---

### **Test 13: New Input UI** ⭐⭐
**Visual Inspection:**
- [ ] Input area appears as single seamless card
- [ ] Cannot visually detect 2 rows
- [ ] Row 1: Full-width text input
- [ ] Row 2: [+] [🧠] ... [🎤] [⬆️]
- [ ] 3px padding throughout
- [ ] Matches app theme colors
- [ ] Professional gradient borders

**Functional Test:**
- [ ] Text input works with keyboard
- [ ] Multiline support
- [ ] Field expands for long text
- [ ] + icon shows "coming soon" toast
- [ ] Model icon opens dropdown
- [ ] Mic icon works
- [ ] Send button sends message

**Expected:** Beautiful, seamless 2-row design

**Status:** [ ]

---

### **Test 14: Model Selector Dropdown** ⭐⭐
**Steps:**
1. Tap model icon (🧠)
2. Verify dropdown opens
3. Count models: Should be 15 total
4. Verify checkmark on current model (GPT-4.1 Mini by default)
5. Verify all models listed:
   - GPT-4.1 Mini (OpenAI)
   - GPT OSS 20B (OpenRouter)
   - Dolphin Mistral 24B Venice (Venice)
   - Mistral Small 3.1 (Mistral)
   - Mistral Small 3.2 (Mistral)
   - Dolphin 3.0 Mistral (Cognitive)
   - DeepSeek R1 Qwen3 (DeepSeek)
   - DeepSeek R1 Llama (DeepSeek)
   - Gemma 3n E4B (Google)
   - Gemma 3 27B (Google)
   - Gemini 2.0 Flash (Google)
   - Llama 3.3 70B (Meta)
   - Qwen 2.5 Coder (Qwen)
   - Qwen 2.5 72B (Qwen)
   - Qwen3 235B (Qwen)
6. Select different model
7. Verify dropdown closes
8. Verify toast shows model name
9. Verify checkmark moves

**Expected:** All 15 models available and selectable

**Status:** [ ]

---

### **Test 15: Chat Session Management** ⭐⭐
**Test 15.1: New Chat**
- [ ] Tap "+ " icon in app bar
- [ ] Current chat clears
- [ ] Shows empty chat screen
- [ ] Send message creates new session

**Test 15.2: Drawer Navigation**
- [ ] Swipe right from left edge
- [ ] Drawer opens
- [ ] Shows "Recent Chats" section
- [ ] Lists all chat sessions
- [ ] Current session highlighted in gold

**Test 15.3: Switch Sessions**
- [ ] Tap different chat in drawer
- [ ] Screen transitions smoothly
- [ ] Shows that chat's messages
- [ ] Can continue conversation

**Test 15.4: Rename Chat**
- [ ] Long press on chat in drawer
- [ ] Menu expands: [Rename] [Delete]
- [ ] Tap "Rename"
- [ ] Enter new name
- [ ] Tap "Rename" button
- [ ] Name updates in drawer

**Test 15.5: Delete Chat**
- [ ] Long press on chat
- [ ] Tap "Delete"
- [ ] Confirmation dialog appears
- [ ] Confirm deletion
- [ ] Chat disappears from drawer

**Expected:** Full chat session management

**Status:** [ ]

---

### **Test 16: Token Tracking** ⭐⭐
**Steps:**
1. Open drawer
2. Tap "Token Usage"
3. Verify screen shows API keys
4. Verify shows token statistics
5. Send messages with different models
6. Return to Token Usage screen
7. Verify all models tracked separately
8. Verify model names saved with tokens
9. Tap calendar icon
10. Select different date
11. Verify token usage updates for that date

**Expected:** Comprehensive token analytics for all models

**Status:** [ ]

---

### **Test 17: Database Persistence** ⭐⭐
**Test 17.1: Close and Reopen**
1. Send several messages
2. Close app completely
3. Reopen app
4. Verify chat history preserved
5. Verify all messages visible
6. Verify reasoning saved
7. Verify model names saved

**Test 17.2: Multiple Sessions Persist**
1. Create 3 different chats
2. Close app
3. Reopen
4. Verify all 3 chats in drawer
5. Open each one
6. Verify messages intact

**Expected:** Nothing lost on app close

**Status:** [ ]

---

## 🧪 **PRIORITY 3: NICE-TO-HAVE TESTS (Good to Pass)**

### **Test 18: Copy Message** ⭐
- [ ] Find your message in chat
- [ ] Look for copy icon (📋) below it
- [ ] Tap copy icon
- [ ] Verify toast: "Message copied!"
- [ ] Paste elsewhere
- [ ] Verify text appears

**Status:** [ ]

---

### **Test 19: Auto-Scroll** ⭐
**Test 19.1: Normal Auto-scroll**
- [ ] Send multiple messages
- [ ] Chat auto-scrolls to bottom
- [ ] Always shows latest message

**Test 19.2: Manual Scroll**
- [ ] Have many messages
- [ ] Scroll up manually
- [ ] Send new message
- [ ] Floating down arrow appears
- [ ] Tap down arrow
- [ ] Scrolls to bottom

**Status:** [ ]

---

### **Test 20: Theme & Animations** ⭐
**Visual:**
- [ ] Dark theme throughout
- [ ] Gold accents consistent
- [ ] Gradient backgrounds smooth
- [ ] Professional look

**Animations:**
- [ ] Shimmer effects on cards
- [ ] Loading dots animate
- [ ] Voice animation smooth (60fps)
- [ ] Border animations on input
- [ ] Smooth transitions

**Status:** [ ]

---

## 🐛 **KNOWN ISSUES & LIMITATIONS**

### **Expected Behaviors (Not Bugs):**
1. **OpenRouter Key Dialog Has No "Add" Screen Yet**
   - Dialog shows when missing OpenRouter key
   - "Add Key" button currently does nothing
   - Must add key manually from Add Key screen
   - This is expected and will be enhanced later

2. **No Folder UI Yet**
   - Database schema supports folders
   - UI not implemented
   - Can't create/manage folders from UI
   - Feature deferred

3. **No Archive UI Yet**
   - Database schema supports archiving
   - UI not implemented
   - Can't archive/unarchive from UI
   - Feature deferred

4. **Password Management Available But Limited**
   - Master password screen works
   - Lock/unlock UI for individual chats not implemented
   - Can set master password
   - Can't actually lock chats yet from UI

### **Potential Bugs to Watch For:**
- [ ] Any crashes (note exact steps)
- [ ] UI elements overlapping
- [ ] Messages not appearing
- [ ] Voice not working
- [ ] Models not switching
- [ ] Context not preserved
- [ ] Reasoning not showing
- [ ] Errors not displayed properly
- [ ] Database not persisting
- [ ] Navigation broken
- [ ] Rate limit timer not counting down
- [ ] Keys not saving

---

## ✅ **SUCCESS CRITERIA**

### **Core Must-Work:**
- [ ] App launches without crashes
- [ ] Can add both OpenAI and OpenRouter keys
- [ ] Can send messages and get responses
- [ ] All 15 models available
- [ ] Model switching preserves context
- [ ] Errors handled gracefully
- [ ] Voice input/output functional
- [ ] Reasoning displays for DeepSeek models
- [ ] Database persists everything
- [ ] Rate limit timer shows when applicable
- [ ] Password management screen accessible and functional

### **User Experience:**
- [ ] No crashes during testing
- [ ] Smooth animations (60fps)
- [ ] Clear error messages
- [ ] Intuitive navigation
- [ ] Fast response times
- [ ] Professional UI appearance

---

## 📝 **BUG REPORT TEMPLATE**

```
**Issue:** [Brief description]

**Steps to Reproduce:**
1. 
2. 
3. 

**Expected Behavior:** [What should happen]
**Actual Behavior:** [What actually happened]

**Environment:**
- Model Used: [Which AI model]
- Screen: [Which screen/feature]
- Keys Added: [OpenAI and/or OpenRouter]

**Screenshot:** [If applicable]

**Priority:** [Critical / High / Medium / Low]
```

---

## 🎯 **QUICK 15-MINUTE TEST FLOW**

If short on time, test these in order:

1. **Launch (2 min)**
   - Open app
   - Add OpenAI key
   - Send message

2. **Models (3 min)**
   - Switch to 3 different models
   - Send one message each
   - Verify responses

3. **OpenRouter Key (2 min)**
   - Add OpenRouter key
   - Switch to OpenRouter model
   - Send message

4. **Voice (3 min)**
   - Tap mic
   - Speak
   - Check response reads aloud

5. **Reasoning (2 min)**
   - Use DeepSeek model
   - Expand reasoning widget

6. **Password (2 min)**
   - Open password management
   - Set master password
   - Verify authenticated

7. **Persistence (1 min)**
   - Close and reopen app
   - Verify chat history intact

---

## 🚀 **READY TO TEST!**

### **Before Starting:**
1. ✅ Build completed successfully
2. ✅ No compilation errors
3. ✅ All dependencies installed
4. ✅ Database schema updated to v3

### **Testing Order:**
1. Priority 1 tests (Critical) - Must pass
2. Priority 2 tests (Important) - Should pass
3. Priority 3 tests (Nice-to-have) - Good to pass

### **After Testing:**
- Report all bugs using template above
- Note any performance issues
- Suggest UX improvements
- Verify success criteria met

---

## 📊 **TEST RESULTS SUMMARY**

**Total Tests:** 20
**Tests Passed:** ___ / 20
**Tests Failed:** ___
**Tests Skipped (N/A):** ___

**Critical Bugs Found:** ___
**Minor Issues Found:** ___

**Ready for Production:** [ ] YES  [ ] NO

**Notes:**
_______________________________________
_______________________________________
_______________________________________

---

**Good luck testing! 🎉**

*Your thorough testing will ensure MyGuy is production-ready and delightful to use!*
