// lib/widgets/common_widgets.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/song.dart';
import '../providers/music_provider.dart';
import 'package:provider/provider.dart';
import 'demo_song_dialog.dart';

// ═══════════════════════════════════
//  GRADIENT TEXT
// ═══════════════════════════════════
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Gradient gradient;

  const GradientText(this.text, {super.key, this.style, this.gradient = AppColors.primaryGrad});

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (b) => gradient.createShader(b),
    child: Text(text, style: (style ?? const TextStyle()).copyWith(color: Colors.white)),
  );
}

// ═══════════════════════════════════
//  GRADIENT BUTTON
// ═══════════════════════════════════
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final double? width;
  final double height;

  const GradientButton({
    super.key, required this.label, this.icon,
    required this.onTap, this.width, this.height = 44,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: width, height: height,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGrad,
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Padding(padding: const EdgeInsets.only(left: 18), child: Icon(icon, color: Colors.white, size: 18)),
            const SizedBox(width: 8),
          ],
          Padding(
            padding: EdgeInsets.symmetric(horizontal: icon != null ? 18 : 24),
            child: Text(label, style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
        ],
      ),
    ),
  );
}

// ═══════════════════════════════════
//  SONG ALBUM ART WIDGET
// ═══════════════════════════════════
class SongArtWidget extends StatelessWidget {
  final Song song;
  final double size;
  final BorderRadius? borderRadius;

  const SongArtWidget({super.key, required this.song, this.size = 48, this.borderRadius});

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      gradient: song.gradient,
      borderRadius: borderRadius ?? BorderRadius.circular(size * 0.22),
      boxShadow: [BoxShadow(color: song.gradientColors.last.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))],
    ),
    child: Center(child: Text(song.emoji, style: TextStyle(fontSize: size * 0.45))),
  );
}

// ═══════════════════════════════════
//  GENRE CHIP
// ═══════════════════════════════════
class GenreChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const GenreChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        gradient: selected ? AppColors.primaryGrad : null,
        color: selected ? null : Colors.white,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: selected ? Colors.transparent : AppColors.border, width: 1.5),
        boxShadow: selected
            ? [BoxShadow(color: AppColors.pink.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))]
            : [const BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 13, fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textMid,
        ),
      ),
    ),
  );
}

// ═══════════════════════════════════
//  EQ ANIMATION
// ═══════════════════════════════════
class EQBars extends StatefulWidget {
  final Color color;
  const EQBars({super.key, this.color = AppColors.pink});
  @override State<EQBars> createState() => _EQBarsState();
}

class _EQBarsState extends State<EQBars> with TickerProviderStateMixin {
  late List<AnimationController> _ctrls;
  late List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _ctrls = List.generate(3, (i) => AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + i * 150),
    )..repeat(reverse: true));
    _anims = _ctrls.map((c) => Tween<double>(begin: 3, end: 16).animate(
      CurvedAnimation(parent: c, curve: Curves.easeInOut),
    )).toList();
  }

  @override
  void dispose() { 
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose(); 
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: List.generate(3, (i) => AnimatedBuilder(
      animation: _anims[i],
      builder: (_, __) => Container(
        width: 3, height: _anims[i].value,
        margin: const EdgeInsets.only(right: 2),
        decoration: BoxDecoration(
          color: widget.color, borderRadius: BorderRadius.circular(2),
        ),
      ),
    )),
  );
}

// ═══════════════════════════════════
//  SONG TILE (table row)
// ═══════════════════════════════════
class SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final bool isPlaying;

  const SongTile({super.key, required this.song, required this.index, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    final mp = context.read<MusicProvider>();
    final isLiked = context.select<MusicProvider, bool>((p) => p.isLiked(song.id));

    return InkWell(
      onTap: () {
        if (song.isLocal) {
          mp.playSong(song);
        } else {
          // Show demo song dialog
          DemoSongDialog.show(context);
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isPlaying ? AppColors.pink.withValues(alpha: 0.07) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: isPlaying
              ? Border.all(color: AppColors.pink.withValues(alpha: 0.25), width: 1.5)
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          children: [
            // Index / EQ
            SizedBox(
              width: 32,
              child: isPlaying
                  ? const EQBars()
                  : Text('${index + 1}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textFaint, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 10),
            // Art
            SongArtWidget(song: song, size: 44),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(song.title,
                          style: GoogleFonts.nunito(
                            fontSize: 14, fontWeight: FontWeight.w800,
                            color: isPlaying ? AppColors.pink : AppColors.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!song.isLocal)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.textFaint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('DEMO',
                            style: GoogleFonts.outfit(fontSize: 8, color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(song.artist,
                    style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textLight),
                  ),
                ],
              ),
            ),
            // Genre Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceDeep,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(song.genre,
                style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textMid, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 10),
            // Like
            GestureDetector(
              onTap: () => mp.toggleLike(song.id),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  key: ValueKey(isLiked),
                  color: isLiked ? AppColors.pink : AppColors.textFaint,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Duration
            Text(song.duration,
              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════
//  FEATURED CARD
// ═══════════════════════════════════
class FeaturedCard extends StatefulWidget {
  final Song song;
  const FeaturedCard({super.key, required this.song});
  @override State<FeaturedCard> createState() => _FeaturedCardState();
}

class _FeaturedCardState extends State<FeaturedCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.select<MusicProvider, bool>((p) => p.isCurrentSong(widget.song.id) && p.isPlaying);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (widget.song.isLocal) {
            context.read<MusicProvider>().playSong(widget.song);
          } else {
            // Show demo song dialog
            DemoSongDialog.show(context);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 160,
          height: 240,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? widget.song.gradientColors.last.withValues(alpha: 0.35)
                    : AppColors.shadow,
                blurRadius: _hovered ? 28 : 12,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: _hovered ? widget.song.gradientColors.last.withValues(alpha: 0.4) : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Art - Fixed height
              Expanded(
                flex: 3,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(gradient: widget.song.gradient),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Center(
                          child: Text(widget.song.emoji, style: const TextStyle(fontSize: 52)),
                        ),
                        // Overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.3)],
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        // Play button
                        AnimatedOpacity(
                          opacity: _hovered || isPlaying ? 1 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGrad, shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.45), blurRadius: 12)],
                                ),
                                child: Icon(
                                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: Colors.white, size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Playing indicator
                        if (isPlaying)
                          Positioned(
                            top: 10, left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.pink, borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const EQBars(color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text('Playing', style: GoogleFonts.outfit(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ),
                        // Demo badge
                        if (!widget.song.isLocal)
                          Positioned(
                            top: 10, right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('DEMO',
                                style: GoogleFonts.outfit(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Info - Fixed height
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Title and Artist
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.song.title,
                              style: GoogleFonts.nunito(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textDark),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            const SizedBox(height: 3),
                            Text(widget.song.artist,
                              style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textLight),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      // Genre and Duration
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGrad,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(widget.song.genre,
                                style: GoogleFonts.outfit(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(widget.song.duration,
                            style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textFaint),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
