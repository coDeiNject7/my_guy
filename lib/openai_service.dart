import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  String apiKey;

  OpenAIService(this.apiKey);

  void updateApiKey(String newKey) {
    apiKey = newKey;
  }

  // Old custom endpoint - keeping as reference
  Future<Map<String, dynamic>?> sendMessage(String message) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final requestPayload = {
      "model": "gpt-4o-mini",
      "messages": [
        {"role": "user", "content": message}
      ],
      "max_tokens": 1000,
      "temperature": 0.7
    };
    
    // Enhanced request logging
    print('=== OpenAI API Request ===');
    print('URL: $url');
    print('Model: gpt-4o-mini');
    print('API Key: ${apiKey.substring(0, 10)}...');
    print('Message being sent: "$message"');
    print('Message Length: ${message.length} characters');
    print('Request Payload: ${jsonEncode(requestPayload)}');
    print('Timestamp: ${DateTime.now().toIso8601String()}');
    print('========================');
    
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode(requestPayload),
    );
    
    // Enhanced response logging
    print('=== OpenAI API Response ===');
    print('Status Code: ${response.statusCode}');
    print('Response Headers: ${response.headers}');
    print('Response Body: ${response.body}');
    print('Response Length: ${response.body.length} characters');
    print('Timestamp: ${DateTime.now().toIso8601String()}');
    print('==========================');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final reply = data['choices']?[0]?['message']?['content'] ?? '';
      final usage = data['usage'] ?? {};
      
      print('=== Token Usage Details ===');
      print('Input Tokens: ${usage['prompt_tokens'] ?? 0}');
      print('Output Tokens: ${usage['completion_tokens'] ?? 0}');
      print('Total Tokens: ${usage['total_tokens'] ?? 0}');
      print('AI Reply: "$reply"');
      print('Reply Length: ${reply.length} characters');
      print('=========================');
      
      return {
        'reply': reply,
        'input_tokens': usage['prompt_tokens'] ?? 0,
        'output_tokens': usage['completion_tokens'] ?? 0,
      };
    } else {
      print('=== API ERROR ===');
      print('Status: ${response.statusCode}');
      print('Error: ${response.body}');
      print('================');
      return null;
    }
  }

}
