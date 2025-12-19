import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_screen.dart';

class ChannelsScreen extends StatefulWidget {
  const ChannelsScreen({super.key});

  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  List<Map<String, dynamic>> _channels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChannels();
  }

  Future<void> _loadChannels() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Заменить на реальные данные из чата
      // Временные данные для демонстрации
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _channels = [
          {
            'id': '1',
            'name': 'Общий чат',
            'last_message': 'Добро пожаловать в чат!',
            'unread_count': 3,
            'updated_at': DateTime.now().subtract(const Duration(minutes: 10)),
          },
          {
            'id': '2',
            'name': 'Работа',
            'last_message': 'Завтра встреча в 10:00',
            'unread_count': 0,
            'updated_at': DateTime.now().subtract(const Duration(hours: 2)),
          },
          {
            'id': '3',
            'name': 'Друзья',
            'last_message': 'Как дела?',
            'unread_count': 1,
            'updated_at': DateTime.now().subtract(const Duration(days: 1)),
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      print('Ошибка загрузки чатов: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Чаты'),
        actions: [
          IconButton(
            onPressed: _loadChannels,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _channels.isEmpty
          ? const Center(
        child: Text('Нет чатов'),
      )
          : ListView.builder(
        itemCount: _channels.length,
        itemBuilder: (context, index) {
          final channel = _channels[index];
          return _buildChannelItem(channel);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showNewChatDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildChannelItem(Map<String, dynamic> channel) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[100],
          child: Text(
            channel['name'][0].toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
        title: Text(
          channel['name'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(channel['last_message']),
        trailing: channel['unread_count'] > 0
            ? CircleAvatar(
          radius: 12,
          backgroundColor: Colors.red,
          child: Text(
            channel['unread_count'].toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        )
            : null,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                channelId: channel['id'],
                channelName: channel['name'],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showNewChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый чат'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Создание новых чатов будет доступно после настройки Stream Chat'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}