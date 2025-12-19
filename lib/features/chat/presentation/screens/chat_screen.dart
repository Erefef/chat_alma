import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final String channelId;
  final String channelName;

  const ChatScreen({
    super.key,
    required this.channelId,
    required this.channelName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    // Временные сообщения для демонстрации
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _messages.addAll([
        {
          'id': '1',
          'text': 'Добро пожаловать в чат!',
          'sender': 'Система',
          'time': DateTime.now().subtract(const Duration(minutes: 30)),
          'isMe': false,
        },
        {
          'id': '2',
          'text': 'Привет всем!',
          'sender': 'Вы',
          'time': DateTime.now().subtract(const Duration(minutes: 25)),
          'isMe': true,
        },
        {
          'id': '3',
          'text': 'Привет! Как дела?',
          'sender': 'Друг',
          'time': DateTime.now().subtract(const Duration(minutes: 20)),
          'isMe': false,
        },
        {
          'id': '4',
          'text': 'Все отлично, спасибо!',
          'sender': 'Вы',
          'time': DateTime.now().subtract(const Duration(minutes: 15)),
          'isMe': true,
        },
      ]);
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'text': _messageController.text,
      'sender': 'Вы',
      'time': DateTime.now(),
      'isMe': true,
    };

    setState(() {
      _messages.add(newMessage);
    });

    _messageController.clear();

    // Симуляция ответа
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'id': '${DateTime.now().millisecondsSinceEpoch}_reply',
            'text': 'Получил ваше сообщение!',
            'sender': 'Автоответ',
            'time': DateTime.now().add(const Duration(seconds: 1)),
            'isMe': false,
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.channelName),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    return Align(
      alignment: message['isMe'] ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        child: Card(
          color: message['isMe'] ? Colors.blue[50] : Colors.white,
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!message['isMe'])
                  Text(
                    message['sender'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                Text(message['text']),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message['time']),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Введите сообщение...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _sendMessage,
            icon: const Icon(Icons.send),
            style: IconButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(dynamic time) {
    if (time is DateTime) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}