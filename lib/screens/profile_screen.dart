import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/drama.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user; // Данные пользователя, полученные при входе

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Метод для подтверждения выхода
  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Выход', style: TextStyle(color: Colors.white)),
        content: const Text('Вы точно хотите выйти из аккаунта?', style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              // Очищаем навигацию и возвращаемся на экран логина
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.user['id'];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Мой профиль'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: _confirmLogout, // Вызов подтверждения выхода
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Блок пользователя
            ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.person, color: Colors.white)),
              title: Text(widget.user['username'], style: const TextStyle(color: Colors.white, fontSize: 20)),
              subtitle: Text(widget.user['email'], style: const TextStyle(color: Colors.grey)),
            ),
            const Divider(color: Colors.grey),

            // Секция: ИЗБРАННОЕ
            _buildSectionTitle('Избранное'),
            SizedBox(
              height: 200,
              child: FutureBuilder<List<Drama>>(
                future: ApiService.getFavorites(userId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  if (snapshot.data!.isEmpty) return const _EmptyHint(text: 'Список пуст');
                  return _buildDramaList(snapshot.data!);
                },
              ),
            ),

            // Секция: ИСТОРИЯ ПРОСМОТРОВ
            _buildSectionTitle('История просмотров'),
            SizedBox(
              height: 200,
              child: FutureBuilder<List<Drama>>(
                future: ApiService.getHistory(userId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  if (snapshot.data!.isEmpty) return const _EmptyHint(text: 'История пуста');
                  return _buildDramaList(snapshot.data!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDramaList(List<Drama> dramas) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: dramas.length,
      itemBuilder: (context, index) {
        final drama = dramas[index];
        return Container(
          width: 130,
          margin: const EdgeInsets.only(left: 16),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(drama.poster, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 5),
              Text(drama.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint({required this.text});
  @override
  Widget build(BuildContext context) {
    return Center(child: Text(text, style: const TextStyle(color: Colors.grey)));
  }
}