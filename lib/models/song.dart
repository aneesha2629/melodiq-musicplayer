// lib/models/song.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Song {
  final int id;
  final String title;
  final String artist;
  final String album;
  final String emoji;
  final String duration;
  final String genre;
  final int gradientIndex;
  final String? filePath; // Path to actual audio file
  final bool isLocal; // Whether it's a local file or demo song

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.emoji,
    required this.duration,
    required this.genre,
    required this.gradientIndex,
    this.filePath,
    this.isLocal = false,
  });

  int get durationSeconds {
    final parts = duration.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  List<Color> get gradientColors =>
      AppColors.songGradients[gradientIndex % AppColors.songGradients.length];

  LinearGradient get gradient => LinearGradient(
        colors: gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'artist': artist,
        'album': album, 'emoji': emoji, 'duration': duration,
        'genre': genre, 'gradientIndex': gradientIndex,
        'filePath': filePath, 'isLocal': isLocal,
      };

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: json['id'],
        title: json['title'],
        artist: json['artist'],
        album: json['album'],
        emoji: json['emoji'],
        duration: json['duration'],
        genre: json['genre'],
        gradientIndex: json['gradientIndex'],
        filePath: json['filePath'],
        isLocal: json['isLocal'] ?? false,
      );

  Song copyWith({
    int? id,
    String? title,
    String? artist,
    String? album,
    String? emoji,
    String? duration,
    String? genre,
    int? gradientIndex,
    String? filePath,
    bool? isLocal,
  }) => Song(
        id: id ?? this.id,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        album: album ?? this.album,
        emoji: emoji ?? this.emoji,
        duration: duration ?? this.duration,
        genre: genre ?? this.genre,
        gradientIndex: gradientIndex ?? this.gradientIndex,
        filePath: filePath ?? this.filePath,
        isLocal: isLocal ?? this.isLocal,
      );
}

// ═══ SONG LIBRARY ═══
class SongLibrary {
  static const List<Song> demoSongs = [
    Song(id: 1,  title: 'Midnight Cascade',    artist: 'Nova Echo',        album: 'Neon Dreams',   emoji: '🌊', duration: '3:42', genre: 'Electronic', gradientIndex: 0),
    Song(id: 2,  title: 'Pink Horizon',         artist: 'Stellar Bloom',    album: 'Bloom EP',      emoji: '🌸', duration: '4:15', genre: 'Pop',        gradientIndex: 1),
    Song(id: 3,  title: 'Blue Neon Nights',     artist: 'DJ Pulse',         album: 'Pulse Vol.1',   emoji: '💙', duration: '3:28', genre: 'Electronic', gradientIndex: 2),
    Song(id: 4,  title: 'Velvet Dreams',        artist: 'Luna Skye',        album: 'Moonlit',       emoji: '🌙', duration: '5:01', genre: 'R&B',        gradientIndex: 3),
    Song(id: 5,  title: 'Electric Feel',        artist: 'Neon Collective',  album: 'Volt',          emoji: '⚡', duration: '3:55', genre: 'Pop',        gradientIndex: 4),
    Song(id: 6,  title: 'Rose Quartz',          artist: 'Aura Waves',       album: 'Crystals',      emoji: '💎', duration: '4:30', genre: 'Chillout',   gradientIndex: 5),
    Song(id: 7,  title: 'Ocean Drive',          artist: 'Coastal Vibes',    album: 'Tides',         emoji: '🌊', duration: '3:18', genre: 'Electronic', gradientIndex: 6),
    Song(id: 8,  title: 'Sakura Rain',          artist: 'JP Collective',    album: 'Hanami',        emoji: '🌸', duration: '4:05', genre: 'J-Pop',      gradientIndex: 7),
    Song(id: 9,  title: 'Neon Pulse',           artist: 'CyberSync',        album: 'Digital',       emoji: '🎆', duration: '2:58', genre: 'Electronic', gradientIndex: 0),
    Song(id: 10, title: 'Sapphire Skies',       artist: 'Dreamer Co.',      album: 'Skyline',       emoji: '💠', duration: '4:44', genre: 'Chillout',   gradientIndex: 1),
    Song(id: 11, title: 'Flamingo Funk',        artist: 'Groove Machine',   album: 'Funky Town',    emoji: '🦩', duration: '3:33', genre: 'Funk',       gradientIndex: 2),
    Song(id: 12, title: 'Crystal Clear',        artist: 'Prisma',           album: 'Spectrum',      emoji: '🔮', duration: '4:12', genre: 'Pop',        gradientIndex: 3),
    Song(id: 13, title: 'Pastel Waves',         artist: 'Soft Palette',     album: 'Canvas',        emoji: '🎨', duration: '3:47', genre: 'Chillout',   gradientIndex: 4),
    Song(id: 14, title: 'Urban Tide',           artist: 'Metro Beats',      album: 'City Grid',     emoji: '🌆', duration: '4:22', genre: 'Hip-Hop',    gradientIndex: 5),
    Song(id: 15, title: 'Bubble Gum Pop',       artist: 'Sugar Rush',       album: 'Candy Store',   emoji: '🍬', duration: '2:55', genre: 'Pop',        gradientIndex: 6),
    Song(id: 16, title: 'Deep Blue Feeling',    artist: 'Oceanic',          album: 'Depths',        emoji: '🌀', duration: '5:15', genre: 'R&B',        gradientIndex: 7),
    Song(id: 17, title: 'Aurora Rush',          artist: 'Galaxy Drift',     album: 'Cosmos',        emoji: '✨', duration: '3:38', genre: 'Electronic', gradientIndex: 0),
    Song(id: 18, title: 'Cherry Blossom Beat',  artist: 'K-Wave Studio',    album: 'Season',        emoji: '🌺', duration: '4:00', genre: 'J-Pop',      gradientIndex: 1),
    Song(id: 19, title: 'Neon Butterfly',       artist: 'Prism Beat',       album: 'Flutter',       emoji: '🦋', duration: '3:20', genre: 'Pop',        gradientIndex: 2),
    Song(id: 20, title: 'Midnight Blueprint',   artist: 'Archi Sound',      album: 'Blueprints',    emoji: '🌃', duration: '4:50', genre: 'Hip-Hop',    gradientIndex: 3),
  ];

  static List<String> getGenres(List<Song> songs) {
    final g = songs.map((s) => s.genre).toSet().toList();
    g.sort();
    return ['All', ...g];
  }
}
