// lib/widgets/player_bar.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MusicProvider>();
    final song = mp.currentSong;

    return Container(
      height: 86,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: AppColors.blue.withOpacity(.10), blurRadius: 30, offset: const Offset(0, -8)),
          BoxShadow(color: AppColors.pink.withOpacity(.07), blurRadius: 20, offset: const Offset(0, -4)),
        ],
        border: Border(top: BorderSide(color: AppColors.border, width: 1.5)),
      ),
      child: Column(
        children: [
          // Progress bar
          _ProgressBar(mp: mp),
          // Controls
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Now playing
                  _NowPlaying(mp: mp, song: song),
                  // Center controls
                  Expanded(child: _Controls(mp: mp, song: song)),
                  // Volume
                  _VolumeSection(mp: mp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final MusicProvider mp;
  const _ProgressBar({required this.mp});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (d) {
      final box = context.findRenderObject() as RenderBox;
      final local = box.globalToLocal(d.globalPosition);
      mp.seek(local.dx / box.size.width);
    },
    onHorizontalDragUpdate: (d) {
      final box = context.findRenderObject() as RenderBox;
      final local = box.globalToLocal(d.globalPosition);
      mp.seek(local.dx / box.size.width);
    },
    child: Stack(
      children: [
        Container(height: 3, color: AppColors.border),
        FractionallySizedBox(
          widthFactor: mp.progress,
          child: Container(
            height: 3,
            decoration: const BoxDecoration(gradient: AppColors.primaryGrad),
          ),
        ),
        Positioned(
          left: mp.progress * MediaQuery.of(context).size.width - 6,
          top: -3,
          child: Container(
            width: 9, height: 9,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGrad,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.pink.withOpacity(.5), blurRadius: 6)],
            ),
          ),
        ),
      ],
    ),
  );
}

class _NowPlaying extends StatelessWidget {
  final MusicProvider mp;
  final song;
  const _NowPlaying({required this.mp, required this.song});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    child: Row(
      children: [
        if (song != null)
          AnimatedRotation(
            turns: mp.isPlaying ? 1 : 0,
            duration: const Duration(seconds: 8),
            child: SongArtWidget(song: song, size: 50, borderRadius: BorderRadius.circular(25)),
          )
        else
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(color: AppColors.surfaceDeep, shape: BoxShape.circle),
            child: const Icon(Icons.music_note_rounded, color: AppColors.textFaint),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              song != null
                  ? GradientText(
                      song!.title,
                      style: GoogleFonts.nunito(fontSize: 13.5, fontWeight: FontWeight.w800),
                    )
                  : Text('Select a song',
                      style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textFaint)),
              if (song != null)
                Text(song!.artist,
                  style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textLight)),
            ],
          ),
        ),
        if (song != null)
          GestureDetector(
            onTap: () => mp.toggleLike(song!.id),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                mp.isLiked(song!.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(mp.isLiked(song!.id)),
                color: mp.isLiked(song!.id) ? AppColors.pink : AppColors.textFaint,
                size: 22,
              ),
            ),
          ),
      ],
    ),
  );
}

class _Controls extends StatelessWidget {
  final MusicProvider mp;
  final song;
  const _Controls({required this.mp, required this.song});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Shuffle
          _IconBtn(
            icon: Icons.shuffle_rounded,
            active: mp.shuffle,
            onTap: mp.toggleShuffle,
            size: 22,
          ),
          const SizedBox(width: 16),
          // Prev
          _IconBtn(icon: Icons.skip_previous_rounded, onTap: mp.playPrevious, size: 28),
          const SizedBox(width: 10),
          // Play/Pause
          GestureDetector(
            onTap: mp.togglePlayPause,
            child: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGrad,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.pink.withOpacity(.4), blurRadius: 18, offset: const Offset(0, 6))],
              ),
              child: Icon(
                mp.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white, size: 26,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Next
          _IconBtn(icon: Icons.skip_next_rounded, onTap: mp.playNext, size: 28),
          const SizedBox(width: 16),
          // Repeat
          _IconBtn(
            icon: mp.repeat == RepeatMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            active: mp.repeat != RepeatMode.none,
            onTap: mp.toggleRepeat,
            size: 22,
          ),
        ],
      ),
      const SizedBox(height: 4),
      // Time labels
      if (song != null)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(mp.formatTime(mp.progressSeconds),
              style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w600)),
            const SizedBox(width: 180),
            Text(song!.duration,
              style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w600)),
          ],
        ),
    ],
  );
}

class _VolumeSection extends StatelessWidget {
  final MusicProvider mp;
  const _VolumeSection({required this.mp});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 180,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Icon(
          mp.volume == 0 ? Icons.volume_off_rounded
              : mp.volume < 0.4 ? Icons.volume_down_rounded
              : Icons.volume_up_rounded,
          color: AppColors.textMid, size: 20,
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 110,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: AppColors.pink,
              inactiveTrackColor: AppColors.border,
              thumbColor: Colors.white,
              overlayColor: AppColors.pink.withOpacity(.15),
            ),
            child: Slider(
              value: mp.volume,
              onChanged: mp.setVolume,
            ),
          ),
        ),
      ],
    ),
  );
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final bool active;

  const _IconBtn({required this.icon, required this.onTap, this.size = 24, this.active = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ShaderMask(
      shaderCallback: (b) => (active ? AppColors.primaryGrad : const LinearGradient(colors: [AppColors.textLight, AppColors.textLight])).createShader(b),
      child: Icon(icon, color: Colors.white, size: size),
    ),
  );
}
