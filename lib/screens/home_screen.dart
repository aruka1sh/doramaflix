import 'package:flutter/material.dart';
import '../models/drama.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart'; // Не забудь создать этот файл
import 'admin_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? user; // Добавили параметр пользователя
  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Drama> _dramas = [];
  List<Drama> _filteredDramas = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _selectedGenre = 'Все';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _genres = [
    'Все', 'Мелодрама', 'Комедия', 'Фэнтези', 'Боевик', 
    'Триллер', 'Детектив', 'Романтика', 'Драма', 'Исторический',
  ];

  @override
  void initState() {
    super.initState();
    _loadDramas();
  }

  Future<void> _loadDramas() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final dramas = await ApiService.getDramas();
      setState(() {
        _dramas = dramas;
        _applyFilters();
        _isLoading = false;
        if (dramas.isEmpty) {
          _hasError = true;
          _errorMessage = 'База данных пуста';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Ошибка подключения к серверу';
      });
    }
  }

  void _applyFilters() {
    List<Drama> filtered = _dramas;
    if (_selectedGenre != 'Все') {
      filtered = filtered.where((drama) => drama.genres.contains(_selectedGenre)).toList();
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((drama) => drama.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    setState(() => _filteredDramas = filtered);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'Doramaflix',
          style: TextStyle(color: Colors.red, fontSize: 26, fontWeight: FontWeight.bold),
        ),
        actions: [
          // Если зашел админ — показываем кнопку админки
          if (widget.user?['role'] == 'admin')
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen())),
            ),
          
          // Иконка профиля (доступна всем вошедшим)
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
            onPressed: () {
              if (widget.user != null) {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => ProfileScreen(user: widget.user!))
                );
              } else {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Поле поиска
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() { _searchQuery = v; _applyFilters(); }),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Поиск дорам...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: _clearSearch) 
                  : null,
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),

          // Список жанров
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _genres.length,
              itemBuilder: (context, index) {
                final genre = _genres[index];
                final isSelected = _selectedGenre == genre;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(genre),
                    selected: isSelected,
                    onSelected: (val) { if(val) setState(() { _selectedGenre = genre; _applyFilters(); }); },
                    backgroundColor: Colors.grey[900],
                    selectedColor: Colors.red,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // Сетка дорам
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Colors.red))
              : _hasError 
                ? _buildErrorWidget()
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, 
                      childAspectRatio: 0.7, 
                      crossAxisSpacing: 15, 
                      mainAxisSpacing: 15
                    ),
                    itemCount: _filteredDramas.length,
                    itemBuilder: (context, index) {
                      final drama = _filteredDramas[index];
                      return _buildDramaCard(drama);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDramaCard(Drama drama) {
    return GestureDetector(
      onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => DetailScreen(
        drama: drama, 
        user: widget.user, // ПЕРЕДАЕМ ЮЗЕРА ТУТ
      ),
    ),
  );
},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(drama.poster, fit: BoxFit.cover, width: double.infinity),
            ),
          ),
          const SizedBox(height: 8),
          Text(drama.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${drama.year}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_errorMessage, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _loadDramas, child: const Text('Обновить')),
        ],
      ),
    );
  }
}