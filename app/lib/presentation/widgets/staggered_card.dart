import 'package:flutter/material.dart';
import '../theme.dart';

class StaggeredCard extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggeredCard({super.key, required this.index, required this.child});

  @override
  State<StaggeredCard> createState() => _StaggeredCardState();
}

class _StaggeredCardState extends State<StaggeredCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: AppTheme.animNormal);
  late final Animation<double> _progress =
      CurvedAnimation(parent: _ctrl, curve: AppTheme.easeOutCurve);

  @override
  void initState() {
    super.initState();
    Future.delayed(AppTheme.staggerDelay * widget.index, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _progress,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
            .animate(_progress),
        child: widget.child,
      ),
    );
  }
}
