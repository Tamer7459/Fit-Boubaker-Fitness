import 'package:flutter/material.dart';

import '../core/theme/colors.dart';

/// زر مع تأثير ضغط (scale animation) عند النقر.
/// يمكن استخدامه במקום FilledButton / OutlinedButton / ElevatedButton.
class AnimatedPressButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Gradient? gradient;
  final double? scaleDown;
  final Duration duration;
  final BorderRadius? borderRadius;
  final double? height;
  final double? minWidth;
  final EdgeInsetsGeometry? padding;

  const AnimatedPressButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
    this.scaleDown = 0.95,
    this.duration = const Duration(milliseconds: 100),
    this.borderRadius,
    this.height,
    this.minWidth,
    this.padding,
  });

  @override
  State<AnimatedPressButton> createState() => _AnimatedPressButtonState();
}

class _AnimatedPressButtonState extends State<AnimatedPressButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleDown ?? 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? _onTapDown : null,
      onTapUp: enabled ? _onTapUp : null,
      onTapCancel: enabled ? _onTapCancel : null,
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          height: widget.height,
          constraints: widget.minWidth != null
              ? BoxConstraints(minWidth: widget.minWidth!)
              : null,
          decoration: BoxDecoration(
            color: widget.gradient != null
                ? null
                : (enabled
                    ? widget.backgroundColor
                    : (widget.backgroundColor ?? Colors.grey)
                        .withValues(alpha: .4)),
            gradient: enabled ? widget.gradient : null,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              onTap: enabled ? widget.onPressed : null,
              child: Container(
                alignment: Alignment.center,
                padding: widget.padding,
                child: DefaultTextStyle(
                  style: TextStyle(
                    color: enabled
                        ? (widget.foregroundColor ?? Colors.white)
                        : (widget.foregroundColor ?? Colors.white)
                            .withValues(alpha: .5),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// زر متحرك مع أيقونة ونص (مثل FilledButton.icon).
class AnimatedPressButtonIcon extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final Widget label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Gradient? gradient;
  final double? scaleDown;
  final Duration duration;
  final BorderRadius? borderRadius;
  final double? height;
  final double? minWidth;
  final EdgeInsetsGeometry? padding;

  const AnimatedPressButtonIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
    this.scaleDown = 0.95,
    this.duration = const Duration(milliseconds: 100),
    this.borderRadius,
    this.height,
    this.minWidth,
    this.padding,
  });

  @override
  State<AnimatedPressButtonIcon> createState() =>
      _AnimatedPressButtonIconState();
}

class _AnimatedPressButtonIconState extends State<AnimatedPressButtonIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleDown ?? 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? _onTapDown : null,
      onTapUp: enabled ? _onTapUp : null,
      onTapCancel: enabled ? _onTapCancel : null,
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          height: widget.height,
          constraints: widget.minWidth != null
              ? BoxConstraints(minWidth: widget.minWidth!)
              : null,
          decoration: BoxDecoration(
            color: widget.gradient != null
                ? null
                : (enabled
                    ? widget.backgroundColor
                    : (widget.backgroundColor ?? Colors.grey)
                        .withValues(alpha: .4)),
            gradient: enabled ? widget.gradient : null,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              onTap: enabled ? widget.onPressed : null,
              child: Container(
                alignment: Alignment.center,
                padding: widget.padding ??
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    widget.icon,
                    const SizedBox(width: 10),
                    DefaultTextStyle(
                      style: TextStyle(
                        color: enabled
                            ? (widget.foregroundColor ?? Colors.white)
                            : (widget.foregroundColor ?? Colors.white)
                                .withValues(alpha: .5),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      child: widget.label,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// زر متحرك مع حدود (مثل OutlinedButton).
class AnimatedPressButtonOutlined extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? borderColor;
  final Color? foregroundColor;
  final double? scaleDown;
  final Duration duration;
  final BorderRadius? borderRadius;
  final double? height;
  final double? minWidth;
  final EdgeInsetsGeometry? padding;

  const AnimatedPressButtonOutlined({
    super.key,
    required this.onPressed,
    required this.child,
    this.borderColor,
    this.foregroundColor,
    this.scaleDown = 0.95,
    this.duration = const Duration(milliseconds: 100),
    this.borderRadius,
    this.height,
    this.minWidth,
    this.padding,
  });

  @override
  State<AnimatedPressButtonOutlined> createState() =>
      _AnimatedPressButtonOutlinedState();
}

class _AnimatedPressButtonOutlinedState
    extends State<AnimatedPressButtonOutlined>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleDown ?? 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? _onTapDown : null,
      onTapUp: enabled ? _onTapUp : null,
      onTapCancel: enabled ? _onTapCancel : null,
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          height: widget.height,
          constraints: widget.minWidth != null
              ? BoxConstraints(minWidth: widget.minWidth!)
              : null,
          decoration: BoxDecoration(
            color: enabled
                ? Colors.transparent
                : Colors.grey.withValues(alpha: .1),
            border: Border.all(
              color: enabled
                  ? (widget.borderColor ?? Brand.primary(context))
                  : Colors.grey.withValues(alpha: .3),
              width: 1.5,
            ),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              onTap: enabled ? widget.onPressed : null,
              child: Container(
                alignment: Alignment.center,
                padding: widget.padding ??
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: DefaultTextStyle(
                  style: TextStyle(
                    color: enabled
                        ? (widget.foregroundColor ??
                            (widget.borderColor ?? Brand.primary(context)))
                        : (widget.borderColor ?? Brand.primary(context))
                            .withValues(alpha: .4),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
