import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/drama.dart';

class ApiService {
  // IP твоего сервера. Убедись, что он совпадает с IP компьютера в сети.
  static const String baseUrl = 'http://172.20.10.2:8080/api';
  
  // --- АВТОРИЗАЦИЯ ---
  
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) return json.decode(response.body);
      return null;
    } catch (e) {
      debugPrint('Ошибка входа: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> register(String username, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'email': email, 'password': password}),
      );
      if (response.statusCode == 200) return json.decode(response.body);
      return null;
    } catch (e) {
      debugPrint('Ошибка регистрации: $e');
      return null;
    }
  }

  // --- ИЗБРАННОЕ ---
  
  static Future<bool> toggleFavorite(int userId, int dramaId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/favorites/toggle'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId, 'dramaId': dramaId}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<List<Drama>> getFavorites(int userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/favorites/$userId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => _mapJsonToDrama(item)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Ошибка получения избранного: $e');
      return [];
    }
  }

  // --- ИСТОРИЯ ---
  
  static Future<void> addToHistory(int userId, int dramaId) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/history/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId, 'dramaId': dramaId}),
      );
    } catch (e) {
      debugPrint('Ошибка истории: $e');
    }
  }

  static Future<List<Drama>> getHistory(int userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/history/$userId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => _mapJsonToDrama(item)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Ошибка получения истории: $e');
      return [];
    }
  }

  // --- РАБОТА С ДОРАМАМИ (ДЛЯ ВСЕХ) ---
  
  static Future<List<Drama>> getDramas() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/dramas'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => _mapJsonToDrama(item)).toList();
      } else {
        throw Exception('Ошибка загрузки: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Ошибка API: $e');
      return [];
    }
  }

  // --- АДМИН-ПАНЕЛЬ (ПОЛЬЗОВАТЕЛИ) ---

  static Future<List<dynamic>> getAllUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      debugPrint('Ошибка получения пользователей: $e');
      return [];
    }
  }

  static Future<bool> deleteUser(int userId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/users/$userId'));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Ошибка при удалении пользователя: $e');
      return false;
    }
  }

  // --- АДМИН-ПАНЕЛЬ (КОНТЕНТ) ---

  static Future<bool> addDrama({
    required String title,
    required String poster,
    required int year,
    required String description,
    required List<String> genres,
    required List<Map<String, dynamic>> episodes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/dramas'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'title': title,
          'poster': poster,
          'year': year,
          'description': description,
          'genres': genres,
          'episodes': episodes,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Ошибка добавления: $e');
      return false;
    }
  }

  static Future<bool> deleteDrama(int dramaId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/dramas/$dramaId'));
      debugPrint('Удаление дорамы $dramaId: статус ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Ошибка при удалении дорамы: $e');
      return false;
    }
  }

  static Future<bool> deleteEpisode(int dramaId, int episodeNumber) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/dramas/$dramaId/episodes/$episodeNumber'),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Ошибка при удалении серии: $e');
      return false;
    }
  }

  // --- ВСПОМОГАТЕЛЬНЫЙ МЕТОД (МАППИНГ) ---

  static Drama _mapJsonToDrama(Map<String, dynamic> json) {
    return Drama(
      id: json['id'],
      title: json['title'] ?? '',
      poster: json['poster'] ?? '',
      year: json['year'] ?? 0,
      description: json['description'] ?? '',
      genres: List<String>.from(json['genres'] ?? []),
      episodes: json['episodes'] != null 
        ? (json['episodes'] as List).map((e) => Episode(
            number: e['number'] ?? 0,
            youtubeId: e['youtube_id'] ?? '',
            duration: e['duration'] ?? '45 мин',
            title: e['title'],
          )).toList()
        : [],
    );
  }
}