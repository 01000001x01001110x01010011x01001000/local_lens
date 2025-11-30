import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_lens/modules/chat/domain/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _repository;

  ChatBloc(this._repository) : super(const ChatState()) {
    on<SendMessage>(_onSendMessage);
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    debugPrint('ChatBloc: Sending message: "${event.message}"');
    final userMessage = ChatMessage(content: event.message, isUser: true);

    emit(
      state.copyWith(
        status: ChatStatus.loading,
        messages: List.from(state.messages)..add(userMessage),
      ),
    );

    try {
      final response = await _repository.sendMessage(event.message);
      debugPrint('ChatBloc: Received response from repository');
      final aiMessage = ChatMessage(content: response, isUser: false);

      emit(
        state.copyWith(
          status: ChatStatus.success,
          messages: List.from(state.messages)..add(aiMessage),
        ),
      );
    } catch (e) {
      debugPrint('ChatBloc Error: $e');
      emit(
        state.copyWith(status: ChatStatus.failure, errorMessage: e.toString()),
      );
    }
  }
}
