import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class GnGridAnimator extends StatefulWidget {
  final List<Widget> children;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final int? durationInMillis;
  final double? verticalOffset;
  final double? horizontalOffset;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final Curve? curve;

  const GnGridAnimator({
    super.key,
    required this.children,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = 8,
    this.crossAxisSpacing = 8,
    this.childAspectRatio = 1,
    this.durationInMillis,
    this.verticalOffset,
    this.horizontalOffset,
    this.padding,
    this.shrinkWrap = true,
    this.physics,
    this.curve,
  });

  @override
  State<GnGridAnimator> createState() => _GnGridAnimatorState();
}

class _GnGridAnimatorState extends State<GnGridAnimator> {
  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: GridView.builder(
        padding: widget.padding,
        shrinkWrap: widget.shrinkWrap,
        physics: widget.physics ?? const ScrollPhysics(),
        itemCount: widget.children.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: widget.crossAxisCount,
          crossAxisSpacing: widget.crossAxisSpacing,
          mainAxisSpacing: widget.mainAxisSpacing,
          childAspectRatio: widget.childAspectRatio,
        ),
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: Duration(milliseconds: widget.durationInMillis ?? 300),
            columnCount: widget.crossAxisCount,
            child: SlideAnimation(
              verticalOffset: widget.verticalOffset ?? 50.0,
              horizontalOffset: widget.horizontalOffset ?? 0.0,
              curve: widget.curve ?? Curves.easeInOut,
              child: FadeInAnimation(
                child: widget.children[index],
              ),
            ),
          );
        },
      ),
    );
  }
}