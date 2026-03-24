// lib/services/audio_service.dart
import 'dart:io';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audiotags/audiotags.dart';
import '../models/song.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  AudioSession? _session;

  AudioPlayer get player => _player;

  // Initialize audio session
  Future<void> init() async {
    _session = await AudioSession.instance;
    await _session!.configure(const AudioSessionConfiguration.music());
  }

  // Play a song
  Future<void> playSong(Song song) async {
    try {
      if (song.isLocal && song.filePath != null) {
        // Play local file
        await _player.setFilePath(song.filePath!);
        await _player.play();
      } else {
        // For demo songs, simulate playback
        print('Demo song: ${song.title} - Simulating playback (no actual audio file)');
        // We can't play demo songs, but we'll simulate the playback state
        // In a real app, you'd have actual audio files or URLs for demo songs
        throw Exception('Demo songs cannot be played. Please import your own music files.');
      }
    } catch (e) {
      print('Error playing song: $e');
      rethrow; // Re-throw so the UI can handle the error
    }
  }

  // Pause/Resume
  Future<void> pause() async => await _player.pause();
  Future<void> resume() async => await _player.play();
  Future<void> stop() async => await _player.stop();

  // Seek
  Future<void> seek(Duration position) async => await _player.seek(position);

  // Volume
  Future<void> setVolume(double volume) async => await _player.setVolume(volume);

  // Get current position
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  // Dispose
  void dispose() {
    _player.dispose();
  }
}

class MusicFileService {
  static final MusicFileService _instance = MusicFileService._internal();
  factory MusicFileService() => _instance;
  MusicFileService._internal();

  // Request storage permission
  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true; // iOS doesn't need explicit storage permission for file picker
  }

  // Pick audio files from device
  Future<List<Song>> pickAudioFiles() async {
    try {
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) return [];

      final songs = <Song>[];
      int id = DateTime.now().millisecondsSinceEpoch;

      for (final file in result.files) {
        if (file.path == null) continue;

        final song = await _createSongFromFile(file.path!, id++);
        if (song != null) songs.add(song);
      }

      return songs;
    } catch (e) {
      print('Error picking audio files: $e');
      return [];
    }
  }

  // Create Song object from audio file
  Future<Song?> _createSongFromFile(String filePath, int id) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;

      // Extract metadata using audiotags
      final tags = await AudioTags.read(filePath);
      
      // Get file name without extension as fallback
      final fileName = file.uri.pathSegments.last;
      final nameWithoutExt = fileName.contains('.') 
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;

      // Extract duration (this is approximate, just_audio would give exact duration)
      final duration = await _getAudioDuration(filePath);

      return Song(
        id: id,
        title: tags?.title?.isNotEmpty == true ? tags!.title! : nameWithoutExt,
        artist: tags?.albumArtist?.isNotEmpty == true ? tags!.albumArtist! : 'Unknown Artist',
        album: tags?.album?.isNotEmpty == true ? tags!.album! : 'Unknown Album',
        genre: tags?.genre?.isNotEmpty == true ? tags!.genre! : 'Unknown',
        duration: _formatDuration(duration),
        emoji: _getEmojiForGenre(tags?.genre ?? 'Unknown'),
        gradientIndex: id % 8, // Cycle through available gradients
        filePath: filePath,
        isLocal: true,
      );
    } catch (e) {
      print('Error creating song from file: $e');
      return null;
    }
  }

  // Get audio duration
  Future<Duration> _getAudioDuration(String filePath) async {
    try {
      final player = AudioPlayer();
      await player.setFilePath(filePath);
      final duration = player.duration ?? Duration.zero;
      await player.dispose();
      return duration;
    } catch (e) {
      return Duration.zero;
    }
  }

  // Format duration to string
  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  // Get emoji based on genre
  String _getEmojiForGenre(String genre) {
    final g = genre.toLowerCase();
    if (g.contains('rock')) return '🎸';
    if (g.contains('pop')) return '🎤';
    if (g.contains('electronic') || g.contains('edm')) return '🎧';
    if (g.contains('jazz')) return '🎷';
    if (g.contains('classical')) return '🎼';
    if (g.contains('hip') || g.contains('rap')) return '🎤';
    if (g.contains('country')) return '🤠';
    if (g.contains('blues')) return '🎺';
    if (g.contains('folk')) return '🪕';
    if (g.contains('metal')) return '🤘';
    return '🎵'; // Default
  }

  // Scan device for audio files (optional advanced feature)
  Future<List<Song>> scanDeviceForMusic() async {
    try {
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) return [];

      // This is a basic implementation
      // In a real app, you'd scan common music directories
      final musicDir = await _getMusicDirectory();
      if (musicDir == null) return [];

      final songs = <Song>[];
      int id = DateTime.now().millisecondsSinceEpoch;

      await for (final entity in musicDir.list(recursive: true)) {
        if (entity is File && _isAudioFile(entity.path)) {
          final song = await _createSongFromFile(entity.path, id++);
          if (song != null) songs.add(song);
        }
      }

      return songs;
    } catch (e) {
      print('Error scanning device for music: $e');
      return [];
    }
  }

  // Get music directory
  Future<Directory?> _getMusicDirectory() async {
    try {
      if (Platform.isAndroid) {
        // Try to get external storage music directory
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final musicDir = Directory('${externalDir.parent.parent.parent.parent.path}/Music');
          if (await musicDir.exists()) return musicDir;
        }
      }
      
      // Fallback to documents directory
      final docsDir = await getApplicationDocumentsDirectory();
      return docsDir;
    } catch (e) {
      return null;
    }
  }

  // Check if file is audio
  bool _isAudioFile(String path) {
    final ext = path.toLowerCase();
    return ext.endsWith('.mp3') || 
           ext.endsWith('.m4a') || 
           ext.endsWith('.wav') || 
           ext.endsWith('.flac') || 
           ext.endsWith('.aac') ||
           ext.endsWith('.ogg');
  }
}