import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../models/drama.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // Контроллеры для формы добавления
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _posterController = TextEditingController();
  final _yearController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  final List<String> _selectedGenres = [];
  final List<Map<String, String>> _episodes = [];
  
  final List<String> availableGenres = [
    'Мелодрама', 'Комедия', 'Фэнтези', 'Боевик', 'Триллер',
    'Детектив', 'Романтика', 'Драма', 'Исторический',
  ];

  // Метод для подтверждения удаления
  Future<bool> _confirmDelete(String message) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Подтверждение', style: TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // Три вкладки: Добавление, Список, Пользователи
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('Админ-панель', style: TextStyle(color: Colors.white)),
          bottom: const TabBar(
            indicatorColor: Colors.red,
            tabs: [
              Tab(icon: Icon(Icons.add), text: 'Создать'),
              Tab(icon: Icon(Icons.movie), text: 'Дорамы'),
              Tab(icon: Icon(Icons.people), text: 'Юзеры'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAddDramaForm(), // Ваша текущая форма
            _buildDramaManagementList(), // Удаление дорам и серий
            _buildUserManagementList(), // Удаление пользователей
          ],
        ),
      ),
    );
  }

  // --- ВКЛАДКА 1: ФОРМА ДОБАВЛЕНИЯ (ВАШ ТЕКУЩИЙ КОД) ---
  Widget _buildAddDramaForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTextFieldWithPaste(controller: _titleController, label: 'Название дорамы *'),
          const SizedBox(height: 16),
          _buildTextFieldWithPaste(controller: _posterController, label: 'URL постера (.jpg) *'),
          const SizedBox(height: 16),
          _buildTextFieldWithPaste(controller: _yearController, label: 'Год *', keyboardType: TextInputType.number),
          const SizedBox(height: 16),
          _buildTextFieldWithPaste(controller: _descriptionController, label: 'Описание *', maxLines: 3),
          const SizedBox(height: 24),
          const Text('Жанры *:', style: TextStyle(color: Colors.white, fontSize: 16)),
          _buildGenreWrap(),
          const SizedBox(height: 24),
          _buildEpisodeHeader(),
          ..._buildEpisodeCards(),
          const SizedBox(height: 24),
          _buildSaveButton(),
        ],
      ),
    );
  }

  // --- ВКЛАДКА 2: УПРАВЛЕНИЕ ДОРАМАМИ И СЕРИЯМИ ---
  Widget _buildDramaManagementList() {
    return FutureBuilder<List<Drama>>(
      future: ApiService.getDramas(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.red));
        }
        final dramas = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            itemCount: dramas.length,
            itemBuilder: (context, index) {
              final drama = dramas[index];
              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ExpansionTile(
                  leading: Image.network(drama.poster, width: 40, fit: BoxFit.cover),
                  title: Text(drama.title, style: const TextStyle(color: Colors.white)),
                  subtitle: Text('ID: ${drama.id} | Серий: ${drama.episodes.length}'),
                  iconColor: Colors.white,
                  collapsedIconColor: Colors.grey,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    onPressed: () async {
                      if (await _confirmDelete('Удалить дораму "${drama.title}" и все её серии?')) {
                        final ok = await ApiService.deleteDrama(drama.id!);
                        if (ok) setState(() {});
                      }
                    },
                  ),
                  children: drama.episodes.map((ep) => ListTile(
                    dense: true,
                    title: Text('Серия ${ep.number}', style: const TextStyle(color: Colors.white70)),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.orange, size: 20),
                      onPressed: () async {
                        if (await _confirmDelete('Удалить серию ${ep.number} из базы данных?')) {
                          final ok = await ApiService.deleteEpisode(drama.id!, ep.number);
                          if (ok) setState(() {});
                        }
                      },
                    ),
                  )).toList(),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // --- ВКЛАДКА 3: УПРАВЛЕНИЕ ПОЛЬЗОВАТЕЛЯМИ ---
  Widget _buildUserManagementList() {
    return FutureBuilder<List<dynamic>>(
      future: ApiService.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.red));
        }
        final users = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isAdmin = user['role'] == 'admin';
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isAdmin ? Colors.red : Colors.grey[800],
                  child: const Icon(Icons.person, color: Colors.white),
                ),
                title: Text(user['username'], style: const TextStyle(color: Colors.white)),
                subtitle: Text(user['email'], style: const TextStyle(color: Colors.grey)),
                trailing: isAdmin 
                  ? const Text('ADMIN', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                  : IconButton(
                      icon: const Icon(Icons.person_remove, color: Colors.red),
                      onPressed: () async {
                        if (await _confirmDelete('Удалить пользователя ${user['username']}?')) {
                          final ok = await ApiService.deleteUser(user['id']);
                          if (ok) setState(() {});
                        }
                      },
                    ),
              );
            },
          ),
        );
      },
    );
  }

  // --- ВСПОМОГАТЕЛЬНЫЕ ВИДЖЕТЫ (ВАШ КОД) ---

  Widget _buildTextFieldWithPaste({required TextEditingController controller, required String label, int maxLines = 1, TextInputType? keyboardType}) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: const TextStyle(color: Colors.grey),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.content_paste, color: Colors.red),
          onPressed: () async {
            final data = await Clipboard.getData('text/plain');
            if (data?.text != null) setState(() => controller.text = data!.text!);
          },
        ),
      ],
    );
  }

  Widget _buildGenreWrap() {
    return Wrap(
      spacing: 8,
      children: availableGenres.map((genre) {
        final isSelected = _selectedGenres.contains(genre);
        return FilterChip(
          label: Text(genre),
          selected: isSelected,
          onSelected: (selected) {
            setState(() => selected ? _selectedGenres.add(genre) : _selectedGenres.remove(genre));
          },
          selectedColor: Colors.red,
          backgroundColor: Colors.grey[800],
          labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey),
        );
      }).toList(),
    );
  }

  Widget _buildEpisodeHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Серии: ${_episodes.length}', style: const TextStyle(color: Colors.white)),
        ElevatedButton(onPressed: _addEpisode, child: const Text('Добавить')),
      ],
    );
  }

  List<Widget> _buildEpisodeCards() {
    return _episodes.asMap().entries.map((entry) {
      return Card(
        color: Colors.grey[900],
        child: ListTile(
          title: Text('Серия ${entry.value['number']}', style: const TextStyle(color: Colors.white)),
          trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _episodes.removeAt(entry.key))),
        ),
      );
    }).toList();
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _saveDrama,
      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(16)),
      child: const Text('Сохранить дораму в БД', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  // Ваш существующий метод _addEpisode
  void _addEpisode() {
    final numController = TextEditingController();
    final ytController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Новая серия', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: numController, decoration: const InputDecoration(labelText: 'Номер'), style: const TextStyle(color: Colors.white)),
            TextField(controller: ytController, decoration: const InputDecoration(labelText: 'YouTube ID'), style: const TextStyle(color: Colors.white)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(onPressed: () {
            setState(() => _episodes.add({'number': numController.text, 'youtubeId': ytController.text}));
            Navigator.pop(context);
          }, child: const Text('Добавить')),
        ],
      ),
    );
  }

  // Ваш существующий метод _saveDrama
  void _saveDrama() async {
    final success = await ApiService.addDrama(
      title: _titleController.text,
      poster: _posterController.text,
      year: int.parse(_yearController.text),
      description: _descriptionController.text,
      genres: _selectedGenres,
      episodes: _episodes.map((e) => {
        'number': int.parse(e['number']!),
        'youtubeId': e['youtubeId']!,
        'duration': '45 мин',
        'title': 'Серия ${e['number']}',
      }).toList(),
    );
    if (success) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Успешно добавлено!')));
      setState(() {
        _titleController.clear();
        _episodes.clear();
        _selectedGenres.clear();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _posterController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}