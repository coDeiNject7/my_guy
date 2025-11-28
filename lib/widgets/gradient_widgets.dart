import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../theme/app_theme.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;

// Animated Background Widget with Different Animation Types
class GradientBackground extends StatefulWidget {
  final Widget child;
  final Gradient? gradient;
  final bool showStars;
  final bool showAnimatedParticles;
  final AnimationType animationType;

  const GradientBackground({
    super.key,
    required this.child,
    this.gradient,
    this.showStars = false,
    this.showAnimatedParticles = true,
    this.animationType = AnimationType.chat,
  });

  @override
  _GradientBackgroundState createState() => _GradientBackgroundState();
}

class _GradientBackgroundState extends State<GradientBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _particleController;
  late Animation<double> _gradientAnimation;
  List<AnimatedParticle> particles = [];

  @override
  void initState() {
    super.initState();
    
    // Gradient animation controller
    _gradientController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _gradientAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _gradientController, curve: Curves.linear),
    );
    _gradientController.repeat();
    
    // Particle animation controller
    _particleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    );
    _particleController.repeat();
    
    // Initialize particles
    _initializeParticles();
  }

  void _initializeParticles() {
    final particleCount = widget.animationType == AnimationType.splash ? 25 : 12;
    final speedMultiplier = widget.animationType == AnimationType.splash ? 1.5 : 0.8;
    final sizeMultiplier = widget.animationType == AnimationType.splash ? 1.8 : 1.0;
    
    particles = List.generate(particleCount, (index) {
      return AnimatedParticle(
        initialX: (index * 73) % 400.0,
        initialY: (index * 97) % 800.0,
        size: (2.0 + (index % 4)) * sizeMultiplier,
        speed: (0.5 + (index % 3) * 0.3) * speedMultiplier,
        opacity: widget.animationType == AnimationType.splash 
            ? 0.2 + (index % 5) * 0.15
            : 0.05 + (index % 5) * 0.08,
        color: index % 3 == 0 
            ? AppColors.accentGold
            : index % 3 == 1 
                ? AppColors.accentPrimary 
                : AppColors.accentSecondary,
      );
    });
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return AnimatedBuilder(
      animation: Listenable.merge([_gradientController, _particleController]),
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryDark,
                AppColors.primaryMedium.withOpacity(0.8),
                AppColors.primaryLight.withOpacity(0.6),
                AppColors.primaryDark,
              ],
              stops: [
                0.0,
                0.3 + 0.2 * _gradientAnimation.value,
                0.7 + 0.2 * _gradientAnimation.value,
                1.0,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Animated particles
              if (widget.showAnimatedParticles)
                ...particles.map((particle) => 
                  _buildAnimatedParticle(particle, size, _particleController.value)
                ),
              
              // Static stars (if enabled)
              if (widget.showStars)
                ...List.generate(20, (index) => _buildStar(context, index, size)),
              
              // Floating orbs (more for splash screen)
              if (widget.showAnimatedParticles)
                ...List.generate(
                  widget.animationType == AnimationType.splash ? 8 : 3, 
                  (index) => _buildFloatingOrb(index, size, _particleController.value)
                ),
              
              // Main content
              widget.child,
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedParticle(AnimatedParticle particle, Size size, double animationValue) {
    final x = (particle.initialX + animationValue * particle.speed * 100) % size.width;
    final y = (particle.initialY + animationValue * particle.speed * 200) % size.height;
    
    return Positioned(
      left: x,
      top: y,
      child: Container(
        width: particle.size,
        height: particle.size,
        decoration: BoxDecoration(
          color: particle.color.withOpacity(particle.opacity),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: particle.color.withOpacity(particle.opacity * 0.5),
              blurRadius: particle.size,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFloatingOrb(int index, Size size, double animationValue) {
    final x = (index * 80 + animationValue * 50) % size.width;
    final y = (index * 120 + animationValue * 30) % size.height;
    final orbSize = 20.0 + (index % 3) * 10;
    
    return Positioned(
      left: x,
      top: y,
      child: Container(
        width: orbSize,
        height: orbSize,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              AppColors.accentGold.withOpacity(0.1),
              AppColors.accentPrimary.withOpacity(0.05),
              Colors.transparent,
            ],
          ),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildStar(BuildContext context, int index, Size size) {
    return Positioned(
      left: (index * 37) % size.width,
      top: (index * 67) % size.height,
      child: AnimatedOpacity(
        duration: Duration(milliseconds: 1000 + (index * 200)),
        opacity: (index % 2 == 0) ? 0.3 : 0.7,
        child: Icon(
          Icons.star,
          color: AppColors.accentGold.withOpacity(0.3),
          size: 2 + (index % 3),
        ),
      ),
    );
  }
}

enum AnimationType {
  splash,
  chat,
}

class AnimatedParticle {
  final double initialX;
  final double initialY;
  final double size;
  final double speed;
  final double opacity;
  final Color color;

  AnimatedParticle({
    required this.initialX,
    required this.initialY,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.color,
  });
}

// Animated Shimmer Effect
class ShimmerWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final bool enabled;

  const ShimmerWidget({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 4),
    this.enabled = true,
  });

  @override
  _ShimmerWidgetState createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Colors.transparent,
                Colors.white24,
                Colors.transparent,
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: widget.child,
        );
      },
    );
  }
}

// Gradient Card Widget
class GradientCard extends StatelessWidget {
  final Widget child;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final bool showShimmer;

  const GradientCard({
    super.key,
    required this.child,
    this.gradient,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.showShimmer = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        gradient: gradient ?? AppColors.cardGradient,
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPrimary.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.primaryLight.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );

    if (showShimmer) {
      card = ShimmerWidget(child: card);
    }

    if (onTap != null || onLongPress != null) {
      return InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        child: card,
      );
    }

    return card;
  }
}

// Glowing Icon Widget
class GlowingIcon extends StatefulWidget {
  final IconData icon;
  final Color? color;
  final double size;
  final bool animate;

  const GlowingIcon({
    super.key,
    required this.icon,
    this.color,
    this.size = 24,
    this.animate = true,
  });

  @override
  _GlowingIconState createState() => _GlowingIconState();
}

class _GlowingIconState extends State<GlowingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (widget.color ?? AppColors.accentPrimary)
                    .withOpacity(_animation.value * 0.5),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            color: widget.color ?? AppColors.accentPrimary,
            size: widget.size,
          ),
        );
      },
    );
  }
}

// Gradient Button Widget
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final TextStyle? textStyle;
  final bool showShimmer;
  final IconData? icon;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.gradient,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius,
    this.textStyle,
    this.showShimmer = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Widget button = Container(
      width: width,
      height: height ?? 56,
      margin: margin,
      decoration: BoxDecoration(
        gradient: gradient ?? AppColors.accentGradient,
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPrimary.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: borderRadius ?? BorderRadius.circular(16),
          child: Padding(
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                ],
                Text(
                  text,
                  style: textStyle ??
                      const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return showShimmer ? ShimmerWidget(child: button) : button;
  }
}

// Animated Loading Dots
class LoadingDots extends StatefulWidget {
  final Color? color;
  final double size;

  const LoadingDots({
    super.key,
    this.color,
    this.size = 8,
  });

  @override
  _LoadingDotsState createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      ),
    );
    _animations = _controllers
        .map((controller) => Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: controller, curve: Curves.easeInOut),
            ))
        .toList();

    for (int i = 0; i < _controllers.length; i++) {
      Timer(Duration(milliseconds: i * 200), () {
        if (mounted && _controllers[i].isAnimating == false) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: (widget.color ?? AppColors.accentPrimary)
                    .withOpacity(_animations[index].value),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}

// Message Bubble with Gradient
class GradientMessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final bool isLoading;

  const GradientMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.isLoading = false,
  });

  void _showCopySnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.accentPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // No prefix for AI messages - just display content
              Flexible(
                flex: isUser ? 1 : 2, // AI responses get more width
                child: Container(
                  padding: isUser 
                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
                      : const EdgeInsets.symmetric(horizontal: 0, vertical: 8), // No padding for AI
                  decoration: isUser ? BoxDecoration(
                    gradient: AppColors.userMessageGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentPrimary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ) : null, // No decoration for AI messages
                  child: isLoading
                      ? const LoadingDots()
                      : (isUser
                          ? SelectableText(
                              text,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                              ),
                            )
                          : CustomMarkdownWidget(
                              data: text,
                              onCodeCopy: (code) {
                                Clipboard.setData(ClipboardData(text: code));
                                _showCopySnackBar(context, 'Code copied!');
                              },
                              onFullCopy: (fullText) {
                                Clipboard.setData(ClipboardData(text: fullText));
                                _showCopySnackBar(context, 'Full response copied!');
                              },
                            )),
                ),
              ),
              if (isUser) ...[
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 16,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: AppColors.textPrimary,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// Custom Markdown Widget for AI responses
class CustomMarkdownWidget extends StatelessWidget {
  final String data;
  final Function(String)? onCodeCopy;
  final Function(String)? onFullCopy;

  const CustomMarkdownWidget({
    Key? key,
    required this.data,
    this.onCodeCopy,
    this.onFullCopy,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkdownBody(
          data: data,
          selectable: true,
          styleSheet: MarkdownStyleSheet(
            p: const TextStyle(color: Colors.white, fontSize: 14),
            strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            em: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic, fontSize: 14),
            h1: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            h2: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            h3: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            code: TextStyle(
              color: AppColors.accentGold,
              backgroundColor: AppColors.primaryDark.withOpacity(0.5),
              fontFamily: 'monospace',
              fontSize: 13,
            ),
            codeblockDecoration: BoxDecoration(
              color: AppColors.primaryDark.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
            ),
            blockquote: const TextStyle(
              color: Colors.white70,
              fontStyle: FontStyle.italic,
              fontSize: 14,
            ),
            blockquoteDecoration: BoxDecoration(
              color: AppColors.primaryMedium.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
              border: const Border(
                left: BorderSide(
                  color: AppColors.accentGold,
                  width: 4,
                ),
              ),
            ),
            listBullet: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          builders: {
            'code': CustomCodeBuilder(
              onCodeCopy: onCodeCopy,
            ),
          },
        ),
        if (onFullCopy != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => onFullCopy!(data),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMedium.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.accentGold.withOpacity(0.3),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy_all,
                        size: 14,
                        color: AppColors.accentGold,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Copy All',
                        style: TextStyle(
                          color: AppColors.accentGold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class CustomCodeBuilder extends MarkdownElementBuilder {
  final Function(String)? onCodeCopy;

  CustomCodeBuilder({this.onCodeCopy});

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    if (element.tag == 'code') {
      final code = element.textContent;
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryDark.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Code block header with copy button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryMedium.withOpacity(0.5),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Code',
                    style: TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (onCodeCopy != null) {
                        onCodeCopy!(code);
                      } else {
                        Clipboard.setData(ClipboardData(text: code));
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.accentGold.withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.copy,
                            size: 12,
                            color: AppColors.accentGold,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Copy',
                            style: TextStyle(
                              color: AppColors.accentGold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Code content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                code,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return null;
  }
}

