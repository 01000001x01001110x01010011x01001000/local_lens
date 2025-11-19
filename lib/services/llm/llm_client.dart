import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LLMClient {
  final Dio _dio;
  LLMClient(this._dio);

  Future<String> completion(String prompt) async {
    final apiKey = dotenv.env['OPENAI_API_KEY'];
    final resp = await _dio.post(
      'https://api.openai.com/v1/chat/completions',
      options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
      data: {
        "model": "gpt-4o-mini", // example - pick appropriate model
        "messages": [{"role": "user", "content": prompt}]
      },
    );
    return resp.data['choices'][0]['message']['content'] as String;
  }
}
