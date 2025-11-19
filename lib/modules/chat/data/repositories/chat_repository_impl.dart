import 'package:local_lens/modules/chat/domain/repositories/chat_repository.dart';
import 'package:local_lens/services/llm/llm_client.dart';

class ChatRepositoryImpl implements ChatRepository {
  final LLMClient _llmClient;

  ChatRepositoryImpl(this._llmClient);

  @override
  Future<String> sendMessage(String message) async {
    return await _llmClient.generateResponse(message);
  }
}
