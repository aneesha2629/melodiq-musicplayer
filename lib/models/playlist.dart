// lib/models/playlist.dart

class Playlist {
  final String id;
  String name;
  String emoji;
  List<int> songIds;
  final int colorIndex;
  final DateTime createdAt;

  Playlist({
    required this.id,
    required this.name,
    required this.emoji,
    required this.songIds,
    required this.colorIndex,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'songIds': songIds,
        'colorIndex': colorIndex,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        id: j['id'],
        name: j['name'],
        emoji: j['emoji'],
        songIds: List<int>.from(j['songIds']),
        colorIndex: j['colorIndex'] ?? 0,
        createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      );

  Playlist copyWith({String? name, String? emoji, List<int>? songIds}) => Playlist(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        songIds: songIds ?? this.songIds,
        colorIndex: colorIndex,
        createdAt: createdAt,
      );
}
