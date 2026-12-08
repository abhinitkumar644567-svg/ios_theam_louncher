import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class MediaPlayerCard extends StatefulWidget {
  const MediaPlayerCard({super.key});

  @override
  State<MediaPlayerCard> createState() => _MediaPlayerCardState();
}

class _MediaPlayerCardState extends State<MediaPlayerCard> {
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return FrostedGlassBox(
      width: 152,
      height: 152,
      borderRadius: 26,
      padding: const EdgeInsets.all(14),
      tintColor: Colors.black.withOpacity(0.32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFA2D48), Color(0xFFFB5C74)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(
                  CupertinoIcons.music_note_2,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              Icon(
                CupertinoIcons.airplayaudio,
                color: Colors.white.withOpacity(0.75),
                size: 20,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isPlaying ? 'Now Playing' : 'Not Playing',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Music & Media',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              GestureDetector(
                onTap: () => HapticFeedback.lightImpact(),
                child: Icon(
                  CupertinoIcons.backward_fill,
                  color: Colors.white.withOpacity(0.85),
                  size: 20,
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _isPlaying = !_isPlaying);
                },
                child: Icon(
                  _isPlaying
                      ? CupertinoIcons.pause_fill
                      : CupertinoIcons.play_fill,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              GestureDetector(
                onTap: () => HapticFeedback.lightImpact(),
                child: Icon(
                  CupertinoIcons.forward_fill,
                  color: Colors.white.withOpacity(0.85),
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
