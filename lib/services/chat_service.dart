import 'package:flutter/material.dart';
import 'chat_screen.dart';

class ChannelsScreen extends StatefulWidget {
  const ChannelsScreen({super.key});

  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  final List<Map<String, dynamic>> _channels = [
    {
      'id': '1',
      'name': 'Общий чат',
      'last_message': 'Добро пожаловать!',
    },
    {
      'id': '2',
      'name': 'Работа',
      'last_message': 'Завтра встреча',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Чаты'),
      ),
      body: ListView.builder(
        itemCount: _channels.length,
        itemBuilder: (context, index) {
          final channel = _channels[index];
          return ListTile(
            leading: CircleAvatar(
              child: Text(channel['name'][0]),
            ),
            title: Text(channel['name']),
            subtitle: Text(channel['last_message']),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    channelName: channel['name'],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Новый чат'),
              content: const Text('Функция в разработке'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}