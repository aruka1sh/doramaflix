// lib/widgets/drama_card.dart
import 'package:flutter/material.dart';

class DramaCard extends StatelessWidget {
  final String title;
  final String poster;
  final String year;
  final VoidCallback onTap;

  const DramaCard({
    super.key,
    required this.title,
    required this.poster,
    required this.year,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // ДОБАВЛЕНО
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                poster,
                height: 180, // УМЕНЬШЕНО с 200 до 180
                width: 140,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 180, // УМЕНЬШЕНО
                    width: 140,
                    color: Colors.grey[800],
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie, color: Colors.white, size: 40),
                        SizedBox(height: 8),
                        Text(
                          'Нет изображения',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 180, // УМЕНЬШЕНО
                    width: 140,
                    color: Colors.grey[800],
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        color: Colors.red,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6), // УМЕНЬШЕНО с 8 до 6
            Text(
              title,
              style: const TextStyle(
                fontSize: 13, // УМЕНЬШЕНО с 14 до 13
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2), // ДОБАВЛЕНО маленький отступ
            Text(
              year,
              style: TextStyle(
                fontSize: 11, // УМЕНЬШЕНО с 12 до 11
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
