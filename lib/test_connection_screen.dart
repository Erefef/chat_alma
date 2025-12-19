import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';

class TestConnectionScreen extends StatefulWidget {
  const TestConnectionScreen({super.key});

  @override
  State<TestConnectionScreen> createState() => _TestConnectionScreenState();
}

class _TestConnectionScreenState extends State<TestConnectionScreen> {
  String _status = 'Проверка подключения...';
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _testConnection();
  }

  Future<void> _testConnection() async {
    try {
      setState(() {
        _status = 'Инициализация Supabase...';
      });

      await Supabase.initialize(
        url: AppConstants.supabaseUrl,
        anonKey: AppConstants.supabaseAnonKey,
      );

      final client = Supabase.instance.client;

      setState(() {
        _status = 'Проверка аутентификации...';
      });

      // Проверяем, что клиент инициализирован
      if (client != null) {
        final authState = client.auth.currentSession;

        setState(() {
          _isConnected = true;
          _status = '✅ Подключение успешно!\n\n'
              'URL: ${AppConstants.supabaseUrl}\n'
              'Клиент инициализирован: Да\n'
              'Текущая сессия: ${authState != null ? "Есть" : "Нет"}';
        });
      } else {
        setState(() {
          _status = '❌ Клиент не инициализирован';
        });
      }
    } catch (e) {
      setState(() {
        _status = '❌ Ошибка подключения: $e\n\n'
            'Проверьте:\n'
            '1. Интернет соединение\n'
            '2. Правильность URL и ключа\n'
            '3. Настройки CORS в Supabase';
      });
      print('Ошибка подключения: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Тест подключения'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Тестирование подключения к Supabase',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isConnected ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isConnected ? Colors.green : Colors.red,
                ),
              ),
              child: Text(
                _status,
                style: TextStyle(
                  color: _isConnected ? Colors.green[800] : Colors.red[800],
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Информация о подключении:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('URL: ${AppConstants.supabaseUrl}'),
                    const SizedBox(height: 8),
                    Text('Ключ: ${AppConstants.supabaseAnonKey.substring(0, 20)}...'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _testConnection,
              child: const Text('Повторить проверку'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('Перейти к приложению'),
            ),
          ],
        ),
      ),
    );
  }
}