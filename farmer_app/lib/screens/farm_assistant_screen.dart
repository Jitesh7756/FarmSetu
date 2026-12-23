
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../services/assistant_service.dart';

class FarmAssistantScreen extends StatefulWidget {
  final String language;

  const FarmAssistantScreen({
    super.key,
    required this.language,
  });

  @override
  State<FarmAssistantScreen> createState() =>
      _FarmAssistantScreenState();
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({
    required this.text,
    required this.isUser,
  });
}

class _FarmAssistantScreenState extends State<FarmAssistantScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final stt.SpeechToText _speech = stt.SpeechToText();

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text:
          'Namaste! Welcome to FarmSetu Assistant.\n\n'
          'You can ask me about onion, tomato, wheat, rice, '
          'fertilizers, pests, crop diseases, irrigation and soil.\n\n'
          'You can type your question or use the microphone.',
      isUser: false,
    ),
  ];

  bool _isLoading = false;
  bool _isListening = false;
  bool _speechAvailable = false;

  String get _speechLocale {
    final language = widget.language.toLowerCase();

    if (language.contains('marathi') || language.contains('मराठी')) {
      return 'mr-IN';
    }

    if (language.contains('hindi') || language.contains('हिन्दी')) {
      return 'hi-IN';
    }

    if (language.contains('tamil') || language.contains('தமிழ்')) {
      return 'ta-IN';
    }

    if (language.contains('telugu') || language.contains('తెలుగు')) {
      return 'te-IN';
    }

    if (language.contains('gujarati') || language.contains('ગુજરાતી')) {
      return 'gu-IN';
    }

    return 'en-IN';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _speech.stop();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage() async {
    final question = _messageController.text.trim();

    if (question.isEmpty || _isLoading) return;

    _messageController.clear();

    if (_isListening) {
      await _speech.stop();
    }

    setState(() {
      _isListening = false;
      _messages.add(
        _ChatMessage(
          text: question,
          isUser: true,
        ),
      );
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final answer = await AssistantService.askQuestion(question);

      if (!mounted) return;

      setState(() {
        _messages.add(
          _ChatMessage(
            text: answer,
            isUser: false,
          ),
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          _ChatMessage(
            text: error.toString().replaceFirst('Exception: ', ''),
            isUser: false,
          ),
        );
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  Future<void> _toggleListening() async {
    if (_isLoading) return;

    if (_isListening) {
      await _speech.stop();

      if (!mounted) return;

      setState(() {
        _isListening = false;
      });

      return;
    }

    try {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;

          if (status == 'notListening' || status == 'done') {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: (error) {
          if (!mounted) return;

          setState(() {
            _isListening = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Voice recognition error: ${error.errorMsg}',
              ),
            ),
          );
        },
      );

      if (!_speechAvailable) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Voice recognition is unavailable. Check Chrome microphone permissions.',
            ),
          ),
        );

        return;
      }

      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;

          setState(() {
            _messageController.text = result.recognizedWords;
            _messageController.selection =
                TextSelection.fromPosition(
              TextPosition(
                offset: _messageController.text.length,
              ),
            );
          });
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: _speechLocale,
        ),
      );

      if (!mounted) return;

      setState(() {
        _isListening = _speech.isListening;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isListening = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to start microphone: $error'),
        ),
      );
    }
  }

  Widget _buildMessage(_ChatMessage message) {
    final alignment = message.isUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    final color = message.isUser
        ? Colors.green.shade700
        : Colors.grey.shade200;

    final textColor = message.isUser
        ? Colors.white
        : Colors.black87;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SelectableText(
              message.text,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              message.isUser ? 'You' : 'FarmSetu Assistant',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestion(String question) {
    return ActionChip(
      avatar: const Icon(Icons.chat_bubble_outline, size: 16),
      label: Text(question),
      onPressed: _isLoading
          ? null
          : () {
              _messageController.text = question;
              _sendMessage();
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FarmSetu Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Clear conversation',
            onPressed: _isLoading
                ? null
                : () {
                    setState(() {
                      _messages
                        ..clear()
                        ..add(
                          const _ChatMessage(
                            text:
                                'Namaste! How can I help with your farming today?',
                            isUser: false,
                          ),
                        );
                    });
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.green.withValues(alpha: 0.08),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(
                      Icons.support_agent,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Farming Assistant',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Ask a question using text or voice',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.circle,
                    color: Colors.green,
                    size: 10,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Ready',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(15),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('FarmSetu is preparing an answer...'),
                        ],
                      ),
                    );
                  }

                  return _buildMessage(_messages[index]);
                },
              ),
            ),
            if (_messages.length == 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Wrap(
                  spacing: 7,
                  runSpacing: 2,
                  children: [
                    _buildSuggestion('How to grow onion?'),
                    _buildSuggestion('Tomato leaf disease'),
                    _buildSuggestion('Fertilizer guidance'),
                  ],
                ),
              ),
            if (_isListening)
              const Padding(
                padding: EdgeInsets.all(7),
                child: Text(
                  'Listening... Speak your question.',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: _isListening
                        ? 'Stop voice input'
                        : 'Speak your question',
                    onPressed: _toggleListening,
                    style: IconButton.styleFrom(
                      backgroundColor: _isListening
                          ? Colors.red.shade100
                          : Colors.green.shade100,
                    ),
                    icon: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                      color: _isListening
                          ? Colors.red
                          : Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ask a farming question...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  IconButton.filled(
                    tooltip: 'Send question',
                    onPressed: _isLoading ? null : _sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
