// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:melodiq/models/song.dart';

void main() {
  group('MelodIQ Tests', () {
    test('Song model works correctly', () {
      const song = Song(
        id: 1,
        title: 'Test Song',
        artist: 'Test Artist',
        album: 'Test Album',
        emoji: '🎵',
        duration: '3:42',
        genre: 'Test',
        gradientIndex: 0,
      );

      expect(song.durationSeconds, 222); // 3*60 + 42
      expect(song.gradientColors.length, 2);
      expect(song.isLocal, false);
    });

    test('Song JSON serialization works', () {
      const song = Song(
        id: 1,
        title: 'Test Song',
        artist: 'Test Artist',
        album: 'Test Album',
        emoji: '🎵',
        duration: '3:42',
        genre: 'Test',
        gradientIndex: 0,
        filePath: '/test/path.mp3',
        isLocal: true,
      );

      final json = song.toJson();
      final restored = Song.fromJson(json);

      expect(restored.title, song.title);
      expect(restored.artist, song.artist);
      expect(restored.filePath, song.filePath);
      expect(restored.isLocal, song.isLocal);
    });

    test('SongLibrary has demo songs', () {
      expect(SongLibrary.demoSongs.isNotEmpty, true);
      expect(SongLibrary.demoSongs.length, 20);
      
      final genres = SongLibrary.getGenres(SongLibrary.demoSongs);
      expect(genres.contains('All'), true);
      expect(genres.length > 1, true);
    });
  });
}
