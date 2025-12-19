import 'package:flutter/material.dart';

class SimpleChatScreen extends StatefulWidget {
  const SimpleChatScreen({super.key});

  @override
  State<SimpleChatScreen> createState() => _SimpleChatScreenState();
}

class _SimpleChatScreenState extends State<SimpleChatScreen> {
  // Список сообщений
  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Добро пожаловать в чат!',
      'sender': 'Система',
      'time': '10:00',
      'isMe': false,
    },
    {
      'text': 'Привет всем!',
      'sender': 'Вы',
      'time': '10:01',
      'isMe': true,
    },
    {
      'text': 'Привет! Как дела?',
      'sender': 'Друг',
      'time': '10:02',
      'isMe': false,
    },
    {
      'text': 'Всё отлично, спасибо!',
      'sender': 'Вы',
      'time': '10:03',
      'isMe': true,
    },
  ];

  // Контроллер для ввода текста
  final TextEditingController _messageController = TextEditingController();

  // Метод для отправки сообщения
  void _sendMessage() {
    // Проверяем, что поле не пустое
    if (_messageController.text.trim().isEmpty) {
      return;
    }

    // Добавляем новое сообщение
    setState(() {
      _messages.add({
        'text': _messageController.text,
        'sender': 'Вы',
        'time': _getCurrentTime(),
        'isMe': true,
      });
    });

    // Очищаем поле ввода
    _messageController.clear();

    // Автоответ через 1 секунду (для демонстрации)
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'text': 'Сообщение получено!',
            'sender': 'Автоответ',
            'time': _getCurrentTime(),
            'isMe': false,
          });
        });
      }
    });
  }

  // Получение текущего времени
  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  // Форматирование времени
  String _formatTime(String time) {
    return time;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Простой чат'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Список сообщений
          Expanded(
            child: ListView.builder(
              reverse: false,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message, context);
              },
            ),
          ),

          // Поле ввода сообщения
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Row(
              children: [
                // Поле для ввода текста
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
                    onSubmitted: (_) => _sendMessage(), // Отправка по Enter
                  ),
                ),

                // Кнопка отправки
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                  ),
                  child: IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send, color: Colors.white),
                    splashRadius: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Виджет для отображения сообщения
  Widget _buildMessageBubble(Map<String, dynamic> message, BuildContext context) {
    return Align(
      alignment: message['isMe'] ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Card(
          elevation: 2,
          color: message['isMe'] ? Colors.blue[50] : Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Отправитель (только для чужих сообщений)
                if (!message['isMe'])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      message['sender'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                // Текст сообщения
                Text(
                  message['text'],
                  style: const TextStyle(fontSize: 16),
                ),

                // Время
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    _formatTime(message['time']),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}