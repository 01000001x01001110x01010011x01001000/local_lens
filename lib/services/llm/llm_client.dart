import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LLMClient {
  final Dio _dio;
  LLMClient(this._dio);

  Future<String> generateResponse(String prompt) async {
    try {
      final apiKey = dotenv.env['OPENAI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        debugPrint('LLMClient Error: OPENAI_API_KEY is missing');
        return "Error: OPENAI_API_KEY not found in .env";
      }

      debugPrint('LLMClient: Sending request to OpenAI...');
      debugPrint('LLMClient: Prompt: "$prompt"');

      final resp = await _dio.post(
        'https://api.openai.com/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(seconds: 20),
        ),
        data: {
          "model": "gpt-3.5-turbo",
          "messages": [
            {"role": "user", "content": prompt},
          ],
        },
      );

      if (resp.statusCode == 200) {
        final content = resp.data['choices'][0]['message']['content'] as String;
        debugPrint('LLMClient: Success! Response length: ${content.length}');
        debugPrint(
          'LLMClient: Response: "${content.substring(0, content.length > 50 ? 50 : content.length)}..."',
        );
        return content;
      } else {
        debugPrint('LLMClient Error: Status ${resp.statusCode}');
        debugPrint('LLMClient Error Data: ${resp.data}');
        return "Error: Failed to fetch response (Status: ${resp.statusCode})";
      }
    } catch (e) {
      debugPrint('LLMClient Exception: $e');
      if (e is DioException) {
        debugPrint('LLMClient DioError: ${e.response?.data}');
      }
      return "Error: $e";
    }
  }
}
