import 'dart:convert';
import 'package:http/http.dart' as http;

class AIModel {
  final String id;
  final String displayName;
  final String provider;
  final bool isOpenRouter;

  AIModel({
    required this.id,
    required this.displayName,
    required this.provider,
    required this.isOpenRouter,
  });
}

class AIService {
  String openaiApiKey;
  String? openrouterApiKey;
  
  static final List<AIModel> availableModels = [
    AIModel(id: 'gpt-4o-mini', displayName: 'GPT-4.1 Mini', provider: 'OpenAI', isOpenRouter: false),
    AIModel(id: 'openai/gpt-oss-20b:free', displayName: 'GPT OSS 20B', provider: 'OpenRouter', isOpenRouter: true),
    AIModel(id: 'cognitivecomputations/dolphin-mistral-24b-venice-edition:free', displayName: 'Dolphin Mistral 24B Venice', provider: 'Venice', isOpenRouter: true),
    AIModel(id: 'mistralai/mistral-small-3.1-24b-instruct:free', displayName: 'Mistral Small 3.1', provider: 'Mistral', isOpenRouter: true),
    AIModel(id: 'mistralai/mistral-small-3.2-24b-instruct:free', displayName: 'Mistral Small 3.2', provider: 'Mistral', isOpenRouter: true),
    AIModel(id: 'cognitivecomputations/dolphin3.0-mistral-24b:free', displayName: 'Dolphin 3.0 Mistral', provider: 'Cognitive', isOpenRouter: true),
    AIModel(id: 'deepseek/deepseek-r1-0528-qwen3-8b:free', displayName: 'DeepSeek R1 Qwen3', provider: 'DeepSeek', isOpenRouter: true),
    AIModel(id: 'deepseek/deepseek-r1-distill-llama-70b:free', displayName: 'DeepSeek R1 Llama', provider: 'DeepSeek', isOpenRouter: true),
    AIModel(id: 'google/gemma-3n-e4b-it:free', displayName: 'Gemma 3n E4B', provider: 'Google', isOpenRouter: true),
    AIModel(id: 'google/gemma-3-27b-it:free', displayName: 'Gemma 3 27B', provider: 'Google', isOpenRouter: true),
    AIModel(id: 'google/gemini-2.0-flash-exp:free', displayName: 'Gemini 2.0 Flash', provider: 'Google', isOpenRouter: true),
    AIModel(id: 'meta-llama/llama-3.3-70b-instruct:free', displayName: 'Llama 3.3 70B', provider: 'Meta', isOpenRouter: true),
    AIModel(id: 'qwen/qwen-2.5-coder-32b-instruct:free', displayName: 'Qwen 2.5 Coder', provider: 'Qwen', isOpenRouter: true),
    AIModel(id: 'qwen/qwen-2.5-72b-instruct:free', displayName: 'Qwen 2.5 72B', provider: 'Qwen', isOpenRouter: true),
    AIModel(id: 'qwen/qwen3-235b-a22b:free', displayName: 'Qwen3 235B', provider: 'Qwen', isOpenRouter: true),
  ];

  AIService(this.openaiApiKey, {this.openrouterApiKey, String? openRouterKey}) {
    // Support both parameter names for backward compatibility
    if (openRouterKey != null) {
      openrouterApiKey = openRouterKey;
    }
  }

  void updateOpenAIKey(String newKey) {
    openaiApiKey = newKey;
  }

  void updateOpenRouterKey(String newKey) {
    openrouterApiKey = newKey;
  }

  Future<Map<String, dynamic>?> sendMessage(
    String message,
    String modelId, {
    List<Map<String, String>>? conversationHistory,
  }) async {
    final model = availableModels.firstWhere(
      (m) => m.id == modelId,
      orElse: () => availableModels[0],
    );

    if (model.isOpenRouter) {
      return _sendToOpenRouter(message, modelId, conversationHistory: conversationHistory);
    } else {
      return _sendToOpenAI(message, modelId, conversationHistory: conversationHistory);
    }
  }

  Future<Map<String, dynamic>?> _sendToOpenAI(
    String message,
    String modelId, {
    List<Map<String, String>>? conversationHistory,
  }) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    
    List<Map<String, String>> messages = [];
    if (conversationHistory != null) {
      messages.addAll(conversationHistory);
    }
    messages.add({"role": "user", "content": message});

    final requestPayload = {
      "model": modelId,
      "messages": messages,
      "max_tokens": 1000,
      "temperature": 0.7
    };

    print('=== OpenAI API Request ===');
    print('Model: $modelId');
    print('Message: "$message"');
    print('========================');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openaiApiKey',
        },
        body: jsonEncode(requestPayload),
      );

      print('=== OpenAI Response ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      print('======================');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data['choices']?[0]?['message']?['content'] ?? '';
        final usage = data['usage'] ?? {};

        return {
          'reply': reply,
          'input_tokens': usage['prompt_tokens'] ?? 0,
          'output_tokens': usage['completion_tokens'] ?? 0,
          'reasoning': null,
          'error': null,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'reply': null,
          'error': errorData['error']?['message'] ?? 'Unknown error occurred',
          'error_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Exception: $e');
      return {
        'reply': null,
        'error': 'Network error: $e',
      };
    }
  }

  Future<Map<String, dynamic>?> _sendToOpenRouter(
    String message,
    String modelId, {
    List<Map<String, String>>? conversationHistory,
  }) async {
    if (openrouterApiKey == null || openrouterApiKey!.isEmpty) {
      return {
        'reply': null,
        'error': 'OpenRouter API key not configured. Please add your OpenRouter key.',
        'needs_key': true,
      };
    }

    final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');
    
    List<Map<String, String>> messages = [];
    if (conversationHistory != null) {
      messages.addAll(conversationHistory);
    }
    messages.add({"role": "user", "content": message});

    final requestPayload = {
      "model": modelId,
      "messages": messages,
    };

    print('=== OpenRouter API Request ===');
    print('Model: $modelId');
    print('Message: "$message"');
    print('============================');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openrouterApiKey',
          'HTTP-Referer': 'https://github.com/yourusername/myguy',
          'X-Title': 'MyGuy AI Chat',
        },
        body: jsonEncode(requestPayload),
      );

      print('=== OpenRouter Response ===');
      print('Status: ${response.statusCode}');
      print('Headers: ${response.headers}');
      print('Body: ${response.body}');
      print('==========================');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choice = data['choices']?[0];
        final message = choice?['message'];
        final reply = message?['content'] ?? '';
        final reasoning = message?['reasoning'];
        final usage = data['usage'] ?? {};

        return {
          'reply': reply,
          'input_tokens': usage['prompt_tokens'] ?? 0,
          'output_tokens': usage['completion_tokens'] ?? 0,
          'reasoning': reasoning,
          'error': null,
        };
      } else if (response.statusCode == 429) {
        // Rate limit error
        final errorData = jsonDecode(response.body);
        final metadata = errorData['error']?['metadata'];
        final headers = metadata?['headers'];
        
        return {
          'reply': null,
          'error': errorData['error']?['message'] ?? 'Rate limit exceeded',
          'error_code': 429,
          'rate_limit_reset': headers?['X-RateLimit-Reset'],
          'rate_limit_remaining': headers?['X-RateLimit-Remaining'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'reply': null,
          'error': errorData['error']?['message'] ?? 'Unknown error occurred',
          'error_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Exception: $e');
      return {
        'reply': null,
        'error': 'Network error: $e',
      };
    }
  }
}
