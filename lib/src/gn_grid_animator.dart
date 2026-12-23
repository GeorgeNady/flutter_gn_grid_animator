import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'gn_grid_animator_controller.dart';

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
  final Axis scrollDirection;
  final Clip clipBehavior;

  /// Pass a [GnGridAnimatorController] for index-based scrolling and visible
  /// index tracking, or any other [ScrollController].
  final ScrollController? controller;

  /// Called when the user scrolls towards the end of the grid.
  final VoidCallback? onScrollReverse;

  /// Called when the user scrolls towards the start of the grid.
  final VoidCallback? onScrollForward;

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
    this.scrollDirection = Axis.vertical,
    this.clipBehavior = Clip.hardEdge,
    this.controller,
    this.onScrollReverse,
    this.onScrollForward,
  });

  @override
  State<GnGridAnimator> createState() => _GnGridAnimatorState();
}

class _GnGridAnimatorState extends State<GnGridAnimator> {
  @override
  Widget build(BuildContext context) {
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        // Ignore scrollables nested inside the grid's items.
        if (notification.depth != 0) return false;
        if (notification.direction == ScrollDirection.reverse) {
          widget.onScrollReverse?.call();
        } else if (notification.direction == ScrollDirection.forward) {
          widget.onScrollForward?.call();
        }
        return false;
      },
      child: AnimationLimiter(
        child: GridView.builder(
          controller: widget.controller,
          scrollDirection: widget.scrollDirection,
          clipBehavior: widget.clipBehavior,
          padding: widget.padding,
          shrinkWrap: widget.shrinkWrap,
          physics: widget.physics ?? const ScrollPhysics(),
          itemCount: widget.children.length,
          gridDelegate: _buildGridDelegate(),
          itemBuilder: (context, index) => _buildAnimatedItem(index),
        ),
      ),
    );
  }

  SliverGridDelegate _buildGridDelegate() {
    final controller = widget.controller;
    if (controller is GnGridAnimatorController) {
      return TrackingGridDelegate(
        controller: controller,
        itemCount: widget.children.length,
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: widget.crossAxisSpacing,
        mainAxisSpacing: widget.mainAxisSpacing,
        childAspectRatio: widget.childAspectRatio,
      );
    }
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: widget.crossAxisCount,
      crossAxisSpacing: widget.crossAxisSpacing,
      mainAxisSpacing: widget.mainAxisSpacing,
      childAspectRatio: widget.childAspectRatio,
    );
  }

  Widget _buildAnimatedItem(int index) {
    return AnimationConfiguration.staggeredGrid(
      position: index,
      duration: Duration(milliseconds: widget.durationInMillis ?? 300),
      columnCount: widget.crossAxisCount,
      child: SlideAnimation(
        verticalOffset: widget.verticalOffset ?? 50.0,
        horizontalOffset: widget.horizontalOffset ?? 0.0,
        curve: widget.curve ?? Curves.easeInOut,
        child: FadeInAnimation(child: widget.children[index]),
      ),
    );
  }
}
