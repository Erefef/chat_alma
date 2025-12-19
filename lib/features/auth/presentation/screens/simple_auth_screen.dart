import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SimpleAuthScreen extends StatefulWidget {
  const SimpleAuthScreen({super.key});

  @override
  State<SimpleAuthScreen> createState() => _SimpleAuthScreenState();
}

class _SimpleAuthScreenState extends State<SimpleAuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isLoading = false;
  bool _isLogin = true;
  String _message = '';

  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (response.user != null) {
        setState(() {
          _message = '✅ Вход успешен! User ID: ${response.user!.id}';
        });
      }
    } catch (e) {
      setState(() {
        _message = '❌ Ошибка входа: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        data: {
          'name': _nameController.text.trim(),
        },
      );

      if (response.user != null) {
        setState(() {
          _message = '✅ Регистрация успешна! Проверьте email для подтверждения';
        });
      }
    } catch (e) {
      setState(() {
        _message = '❌ Ошибка регистрации: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      setState(() {
        _message = '✅ Выход выполнен';
      });
    } catch (e) {
      setState(() {
        _message = '❌ Ошибка выхода: $e';
      });
    }
  }

  Future<void> _checkSession() async {
    final session = Supabase.instance.client.auth.currentSession;
    final user = Supabase.instance.client.auth.currentUser;

    setState(() {
      if (session != null && user != null) {
        _message = '📱 Текущий пользователь:\n'
            'ID: ${user.id}\n'
            'Email: ${user.email}\n'
            'Имя: ${user.userMetadata?['name'] ?? 'Не указано'}';
      } else {
        _message = '🔒 Нет активной сессии';
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Auth Demo'),
        actions: [
          IconButton(
            onPressed: _checkSession,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Переключатель логин/регистрация
            SegmentedButton(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Вход'),
                  icon: Icon(Icons.login),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Регистрация'),
                  icon: Icon(Icons.person_add),
                ),
              ],
              selected: {_isLogin},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _isLogin = newSelection.first;
                  _message = '';
                });
              },
            ),

            const SizedBox(height: 30),

            // Форма
            if (!_isLogin)
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Имя',
                  border: OutlineInputBorder(),
                ),
              ),

            if (!_isLogin) const SizedBox(height: 16),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Пароль',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),

            const SizedBox(height: 24),

            // Кнопка
            ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (_isLogin) {
                  _signIn();
                } else {
                  _signUp();
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : Text(_isLogin ? 'Войти' : 'Зарегистрироваться'),
            ),

            const SizedBox(height: 30),

            // Сообщение
            if (_message.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _message.contains('✅')
                      ? Colors.green[50]
                      : _message.contains('❌')
                      ? Colors.red[50]
                      : Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _message.contains('✅')
                        ? Colors.green
                        : _message.contains('❌')
                        ? Colors.red
                        : Colors.blue,
                  ),
                ),
                child: Text(
                  _message,
                  style: TextStyle(
                    color: _message.contains('✅')
                        ? Colors.green[800]
                        : _message.contains('❌')
                        ? Colors.red[800]
                        : Colors.blue[800],
                  ),
                ),
              ),

            const SizedBox(height: 30),

            // Информация о подключении
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Информация о подключении:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    FutureBuilder(
                      future: Supabase.instance.client.from('users').select('count').maybeSingle(),
                      builder: (context, snapshot) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Supabase подключен: ✅'),
                            Text('Пользователей в таблице: ${snapshot.data?['count'] ?? '...'}'),
                            Text('Текущая сессия: ${Supabase.instance.client.auth.currentSession != null ? "Активна" : "Нет"}'),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}