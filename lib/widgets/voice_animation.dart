import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

class VoiceAnimationOverlay extends StatefulWidget {
  final bool isListening;
  final double soundLevel;
  final VoidCallback onCancel;

  const VoiceAnimationOverlay({
    Key? key,
    required this.isListening,
    required this.soundLevel,
    required this.onCancel,
  }) : super(key: key);

  @override
  State<VoiceAnimationOverlay> createState() => _VoiceAnimationOverlayState();
}

class _VoiceAnimationOverlayState extends State<VoiceAnimationOverlay>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double clampOpacity(double v) => v.clamp(0.0, 1.0);
    final size = MediaQuery.of(context).size;
    final maxDiameter = size.shortestSide * 0.9;
    final outerCalc = 280 + (widget.soundLevel * 60);
    final middleCalc = 200 + (widget.soundLevel * 40);

    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Voice animation
            Stack(
              alignment: Alignment.center,
              children: [
                // Layer 3: Dust (outermost)
                AnimatedBuilder(
                  animation: Listenable.merge([_rotationController, _waveController]),
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _rotationController.value * 2 * math.pi,
                      child: Container(
                        width: math.min(maxDiameter, outerCalc),
                        height: math.min(maxDiameter, outerCalc),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.accentGold.withOpacity(0.1),
                              AppColors.accentPrimary.withOpacity(clampOpacity(0.15 + widget.soundLevel * 0.2)),
                              AppColors.accentSecondary.withOpacity(0.05),
                            ],
                            stops: const [0.3, 0.6, 1.0],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Layer 2: Sand Dust (middle)
                AnimatedBuilder(
                  animation: Listenable.merge([_rotationController, _pulseController]),
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: -_rotationController.value * 2 * math.pi * 0.7,
                      child: Container(
                        width: math.min(maxDiameter * 0.8, middleCalc),
                        height: math.min(maxDiameter * 0.8, middleCalc),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.accentGold.withOpacity(clampOpacity(0.25 + widget.soundLevel * 0.25)),
                              AppColors.accentPrimary.withOpacity(clampOpacity(0.3 + widget.soundLevel * 0.3)),
                              AppColors.accentSecondary.withOpacity(0.15),
                            ],
                            stops: const [0.2, 0.5, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentGold.withOpacity(clampOpacity(0.3 + widget.soundLevel * 0.3)),
                              blurRadius: 40 + (widget.soundLevel * 30),
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // Layer 1: Sand Core (innermost)
                AnimatedBuilder(
                  animation: Listenable.merge([_pulseController, _waveController]),
                  builder: (context, child) {
                    final pulseValue = _pulseController.value;
                    final baseSize = 140.0;
                    final soundMultiplier = 1 + (widget.soundLevel * 0.5);
                    final coreSize = baseSize * (0.9 + pulseValue * 0.2) * soundMultiplier;
                    
                    return Container(
                      width: math.min(maxDiameter * 0.65, coreSize),
                      height: math.min(maxDiameter * 0.65, coreSize),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.accentGold.withOpacity(0.9),
                            AppColors.accentPrimary.withOpacity(0.7),
                            AppColors.accentGold.withOpacity(0.5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentGold.withOpacity(clampOpacity(0.6 + widget.soundLevel * 0.4)),
                            blurRadius: 60 + (widget.soundLevel * 40),
                            spreadRadius: 20,
                          ),
                          BoxShadow(
                            color: AppColors.accentPrimary.withOpacity(clampOpacity(0.4 + widget.soundLevel * 0.3)),
                            blurRadius: 80,
                            spreadRadius: 30,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.mic,
                          size: 50 + (widget.soundLevel * 20),
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),

                // Animated particles
                ...List.generate(12, (index) {
                  return AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, child) {
                      final angle = (index / 12) * 2 * math.pi + (_waveController.value * 2 * math.pi);
                      final distance = 120 + (widget.soundLevel * 30) + (math.sin(_waveController.value * math.pi * 2) * 20);
                      
                      return Transform.translate(
                        offset: Offset(
                          math.cos(angle) * distance,
                          math.sin(angle) * distance,
                        ),
                        child: Container(
                          width: 8 + (widget.soundLevel * 4),
                          height: 8 + (widget.soundLevel * 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accentGold.withOpacity(0.6),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentGold.withOpacity(0.8),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ],
            ),

            const SizedBox(height: 40),

            // Status text
            Text(
              widget.isListening ? 'Listening...' : 'Processing...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              widget.isListening ? 'Speak now' : 'Please wait',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            // Cancel button
            GestureDetector(
              onTap: widget.onCancel,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.4),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.close, color: Colors.white, size: 24),
                    SizedBox(width: 10),
                    Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
