// lib/providers/music_provider.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../services/audio_service.dart';

enum RepeatMode { none, one, all }
enum AppView { home, trending, liked, recent, search, playlist }

class MusicProvider extends ChangeNotifier {
  // ── Services ──
  final AudioService _audioService = AudioService();
  final MusicFileService _fileService = MusicFileService();

  // ── Playback State ──
  Song? _currentSong;
  bool _isPlaying = false;
  bool _shuffle = false;
  RepeatMode _repeat = RepeatMode.none;
  double _volume = 0.7;
  double _progress = 0.0; // 0.0 → 1.0
  int _progressSeconds = 0;
  Duration _totalDuration = Duration.zero;

  // ── App State ──
  AppView _view = AppView.home;
  String _searchQuery = '';
  String _selectedGenre = 'All';
  String? _currentPlaylistId;
  List<int> _likedIds = [];
  List<int> _recentIds = [];
  List<Playlist> _playlists = [];
  
  // ── Song Library ──
  List<Song> _allSongs = [...SongLibrary.demoSongs]; // Start with demo songs
  List<Song> _localSongs = []; // User's imported songs

  // ── Timer & Streams ──
  Timer? _timer;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _playerStateSubscription;

  // Getters
  Song? get currentSong       => _currentSong;
  bool get isPlaying          => _isPlaying;
  bool get shuffle            => _shuffle;
  RepeatMode get repeat       => _repeat;
  double get volume           => _volume;
  double get progress         => _progress;
  int get progressSeconds     => _progressSeconds;
  Duration get totalDuration  => _totalDuration;
  AppView get view            => _view;
  String get searchQuery      => _searchQuery;
  String get selectedGenre    => _selectedGenre;
  String? get currentPlaylistId => _currentPlaylistId;
  List<int> get likedIds      => _likedIds;
  List<int> get recentIds     => _recentIds;
  List<Playlist> get playlists => _playlists;
  List<Song> get allSongs     => _allSongs;
  List<Song> get localSongs   => _localSongs;

  bool isLiked(int id)        => _likedIds.contains(id);
  bool isCurrentSong(int id)  => _currentSong?.id == id;

  List<Song> get songs {
    var filtered = _allSongs.where((s) {
      if (_selectedGenre != 'All' && s.genre != _selectedGenre) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return s.title.toLowerCase().contains(q) ||
               s.artist.toLowerCase().contains(q) ||
               s.album.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    if (_shuffle) filtered.shuffle();
    return filtered;
  }

  List<String> get genres => SongLibrary.getGenres(_allSongs);

  // ── INITIALIZATION ──
  Future<void> init() async {
    await _audioService.init();
    await _loadPreferences();
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    // Listen to position changes
    _positionSubscription = _audioService.positionStream.listen((position) {
      _progressSeconds = position.inSeconds;
      if (_totalDuration.inSeconds > 0) {
        _progress = position.inSeconds / _totalDuration.inSeconds;
      }
      notifyListeners();
    });

    // Listen to duration changes
    _durationSubscription = _audioService.durationStream.listen((duration) {
      if (duration != null) {
        _totalDuration = duration;
        notifyListeners();
      }
    });

    // Listen to player state changes
    _playerStateSubscription = _audioService.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      
      // Handle song completion
      if (state.processingState == ProcessingState.completed) {
        _handleSongCompletion();
      }
      
      notifyListeners();
    });
  }

  void _handleSongCompletion() {
    switch (_repeat) {
      case RepeatMode.one:
        if (_currentSong != null) playSong(_currentSong!);
        break;
      case RepeatMode.all:
        playNext();
        break;
      case RepeatMode.none:
        playNext();
        break;
    }
  }

  // ── AUDIO FILE MANAGEMENT ──
  Future<void> importAudioFiles() async {
    try {
      final newSongs = await _fileService.pickAudioFiles();
      if (newSongs.isNotEmpty) {
        _localSongs.addAll(newSongs);
        _allSongs.addAll(newSongs);
        await _saveLocalSongs();
        notifyListeners();
      }
    } catch (e) {
      print('Error importing audio files: $e');
    }
  }

  Future<void> scanDeviceForMusic() async {
    try {
      final scannedSongs = await _fileService.scanDeviceForMusic();
      if (scannedSongs.isNotEmpty) {
        // Remove duplicates based on file path
        final existingPaths = _localSongs.map((s) => s.filePath).toSet();
        final newSongs = scannedSongs.where((s) => !existingPaths.contains(s.filePath)).toList();
        
        if (newSongs.isNotEmpty) {
          _localSongs.addAll(newSongs);
          _allSongs.addAll(newSongs);
          await _saveLocalSongs();
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error scanning device for music: $e');
    }
  }

  void removeSong(int songId) {
    _allSongs.removeWhere((s) => s.id == songId);
    _localSongs.removeWhere((s) => s.id == songId);
    _likedIds.remove(songId);
    _recentIds.remove(songId);
    
    // Remove from playlists
    for (final playlist in _playlists) {
      playlist.songIds.remove(songId);
    }
    
    _saveLocalSongs();
    _savePreferences();
    notifyListeners();
  }

  // ── PLAYBACK CONTROLS ──
  Future<void> playSong(Song song) async {
    _currentSong = song;
    _addToRecent(song.id);
    
    try {
      await _audioService.playSong(song);
      _isPlaying = true;
    } catch (e) {
      print('Error playing song: $e');
      _isPlaying = false;
      
      // If it's a demo song, show helpful message
      if (!song.isLocal) {
        _showDemoSongMessage();
      }
    }
    
    notifyListeners();
  }

  void _showDemoSongMessage() {
    // This will be handled by the UI layer
    // We'll add a getter to check if last error was demo song
    _lastError = 'Demo songs cannot be played. Please import your own music files from the sidebar.';
  }

  String? _lastError;
  String? get lastError => _lastError;
  
  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (_currentSong == null) return;
    
    if (_isPlaying) {
      await _audioService.pause();
    } else {
      await _audioService.resume();
    }
  }

  Future<void> playNext() async {
    if (_currentSong == null) return;
    
    final currentIndex = songs.indexWhere((s) => s.id == _currentSong!.id);
    if (currentIndex == -1) return;
    
    final nextIndex = (currentIndex + 1) % songs.length;
    await playSong(songs[nextIndex]);
  }

  Future<void> playPrevious() async {
    if (_currentSong == null) return;
    
    final currentIndex = songs.indexWhere((s) => s.id == _currentSong!.id);
    if (currentIndex == -1) return;
    
    final prevIndex = currentIndex == 0 ? songs.length - 1 : currentIndex - 1;
    await playSong(songs[prevIndex]);
  }

  Future<void> seek(double position) async {
    final duration = _totalDuration.inSeconds * position;
    await _audioService.seek(Duration(seconds: duration.round()));
  }

  Future<void> setVolume(double vol) async {
    _volume = vol.clamp(0.0, 1.0);
    await _audioService.setVolume(_volume);
    notifyListeners();
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    switch (_repeat) {
      case RepeatMode.none: _repeat = RepeatMode.all; break;
      case RepeatMode.all: _repeat = RepeatMode.one; break;
      case RepeatMode.one: _repeat = RepeatMode.none; break;
    }
    notifyListeners();
  }

  // ── UI CONTROLS ──
  void setView(AppView v) { _view = v; notifyListeners(); }
  void setSearchQuery(String q) { _searchQuery = q; notifyListeners(); }
  void setGenre(String g) { _selectedGenre = g; notifyListeners(); }
  void setCurrentPlaylist(String? id) { _currentPlaylistId = id; notifyListeners(); }

  void toggleLike(int id) {
    if (_likedIds.contains(id)) {
      _likedIds.remove(id);
    } else {
      _likedIds.add(id);
    }
    _savePreferences();
    notifyListeners();
  }

  void _addToRecent(int id) {
    _recentIds.remove(id);
    _recentIds.insert(0, id);
    if (_recentIds.length > 50) _recentIds = _recentIds.take(50).toList();
    _savePreferences();
  }

  // ── PLAYLIST MANAGEMENT ──
  void createPlaylist(String name, String emoji) {
    final pl = Playlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name, emoji: emoji, songIds: [], colorIndex: _playlists.length % 8,
    );
    _playlists.add(pl);
    _savePreferences();
    notifyListeners();
  }

  void addToPlaylist(String playlistId, int songId) {
    final pl = _playlists.firstWhere((p) => p.id == playlistId);
    if (!pl.songIds.contains(songId)) {
      pl.songIds.add(songId);
      _savePreferences();
      notifyListeners();
    }
  }

  void removeFromPlaylist(String playlistId, int songId) {
    final pl = _playlists.firstWhere((p) => p.id == playlistId);
    pl.songIds.remove(songId);
    _savePreferences();
    notifyListeners();
  }

  void deletePlaylist(String id) {
    _playlists.removeWhere((p) => p.id == id);
    if (_currentPlaylistId == id) _currentPlaylistId = null;
    _savePreferences();
    notifyListeners();
  }

  // ── PERSISTENCE ──
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    _volume = prefs.getDouble('volume') ?? 0.7;
    _shuffle = prefs.getBool('shuffle') ?? false;
    _repeat = RepeatMode.values[prefs.getInt('repeat') ?? 0];
    
    final likedJson = prefs.getString('liked');
    if (likedJson != null) _likedIds = List<int>.from(jsonDecode(likedJson));
    
    final recentJson = prefs.getString('recent');
    if (recentJson != null) _recentIds = List<int>.from(jsonDecode(recentJson));
    
    final playlistsJson = prefs.getString('playlists');
    if (playlistsJson != null) {
      final List<dynamic> list = jsonDecode(playlistsJson);
      _playlists = list.map((j) => Playlist.fromJson(j)).toList();
    }

    // Load local songs
    await _loadLocalSongs();
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume', _volume);
    await prefs.setBool('shuffle', _shuffle);
    await prefs.setInt('repeat', _repeat.index);
    await prefs.setString('liked', jsonEncode(_likedIds));
    await prefs.setString('recent', jsonEncode(_recentIds));
    await prefs.setString('playlists', jsonEncode(_playlists.map((p) => p.toJson()).toList()));
  }

  Future<void> _loadLocalSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final localSongsJson = prefs.getString('localSongs');
    if (localSongsJson != null) {
      final List<dynamic> list = jsonDecode(localSongsJson);
      _localSongs = list.map((j) => Song.fromJson(j)).toList();
      
      // Add to all songs (remove demo songs that might conflict)
      _allSongs = [...SongLibrary.demoSongs, ..._localSongs];
    }
  }

  Future<void> _saveLocalSongs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('localSongs', jsonEncode(_localSongs.map((s) => s.toJson()).toList()));
  }

  // ── UTILITY ──
  String formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() { 
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _audioService.dispose();
    super.dispose(); 
  }
}