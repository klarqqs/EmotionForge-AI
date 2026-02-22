import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmotionOrb extends StatefulWidget {
  final String? emotion;
  final bool isAnimating;

  const EmotionOrb({super.key, this.emotion, this.isAnimating = false});

  @override
  State<EmotionOrb> createState() => _EmotionOrbState();
}

class _EmotionOrbState extends State<EmotionOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _orbColor {
    if (widget.emotion == null) return EmotionColors.primary;
    return emotionColor(widget.emotion!);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (context, child) {
          return Transform.scale(
            scale: widget.isAnimating ? _pulseAnim.value : 1.0,
            child: SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glow rings
                  ...List.generate(3, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      width: 160.0 - (i * 20),
                      height: 160.0 - (i * 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _orbColor.withOpacity(0.08 - (i * 0.02)),
                          width: 1,
                        ),
                      ),
                    );
                  }),

                  // Core orb
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOut,
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _orbColor.withOpacity(0.9),
                          _orbColor.withOpacity(0.4),
                          _orbColor.withOpacity(0.1),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _orbColor.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                        BoxShadow(
                          color: _orbColor.withOpacity(0.2),
                          blurRadius: 60,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                    child: widget.isAnimating
                        ? const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white70,
                              ),
                            ),
                          )
                        : widget.emotion != null
                        ? Center(
                            child: Text(
                              emotionEmoji(widget.emotion!),
                              style: const TextStyle(fontSize: 28),
                            ),
                          )
                        : const Icon(
                            Icons.auto_awesome,
                            color: Colors.white60,
                            size: 28,
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
