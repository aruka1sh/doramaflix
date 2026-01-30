// lib/models/drama.dart
class Drama {
  final int? id;
  final String title;
  final String poster;
  final int year;
  final String description;
  final List<String> genres;
  final List<Episode> episodes;

  Drama({
    this.id,
    required this.title,
    required this.poster,
    required this.year,
    required this.description,
    required this.genres,
    required this.episodes,
  });
}

class Episode {
  final int number;
  final String youtubeId;
  final String duration;
  final String? title;

  Episode({
    required this.number,
    required this.youtubeId,
    this.duration = '45 мин',
    this.title,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      number: json['number'] as int,
      youtubeId: json['youtube_id'] as String,
      duration: json['duration'] as String? ?? '45 мін',
      title: json['title'] as String?,
    );
  }
}
