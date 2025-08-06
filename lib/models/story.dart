
import 'user.dart';

/// Représente un seul élément multimédia (image/vidéo) dans une story.
class StoryItem {
  final String url;
  final Duration duration;
  final MediaType mediaType;

  StoryItem({
    required this.url,
    this.duration = const Duration(seconds: 5), // Durée par défaut de 5 secondes
    required this.mediaType,
  });
}

/// Représente l'ensemble des stories publiées par un utilisateur.
class Story {
  final User user;
  final List<StoryItem> items;

  Story({
    required this.user,
    required this.items,
  });
}

/// Enumération pour différencier les types de médias dans une story.
enum MediaType { 
  image, 
  video 
}