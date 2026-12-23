import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A [ScrollController] that can also scroll a `GnGridAnimator` to an item by
/// its index and report which items are visible.
class GnGridAnimatorController extends ScrollController {
  final ValueNotifier<int?> _firstVisibleIndexNotifier = ValueNotifier(null);
  final ValueNotifier<int?> _lastVisibleIndexNotifier = ValueNotifier(null);

  _GridMetrics? _metrics;
  bool _updateScheduled = false;
  bool _disposed = false;

  /// A listenable for the index of the first visible item.
  /// Use this with [ValueListenableBuilder] to update the UI in real-time.
  ValueListenable<int?> get firstVisibleIndexListenable =>
      _firstVisibleIndexNotifier;

  /// A listenable for the index of the last visible item.
  /// Use this with [ValueListenableBuilder] to update the UI in real-time.
  ValueListenable<int?> get lastVisibleIndexListenable =>
      _lastVisibleIndexNotifier;

  /// Returns true once a grid using this controller has been laid out.
  bool get isIndexControllerAttached => hasClients && _metrics != null;

  /// The index of the first item that is at least partly visible, or null.
  int? get firstVisibleIndex => _visibleRange?.$1;

  /// The index of the last item that is at least partly visible, or null.
  int? get lastVisibleIndex => _visibleRange?.$2;

  /// Scrolls to the row (or column, in a horizontal grid) holding [index].
  ///
  /// [alignment] places the leading edge of the item in the viewport: 0 is the
  /// start of the viewport, 0.5 the middle.
  void scrollToIndex(
    int index, {
    Duration duration = const Duration(milliseconds: 500),
    Curve curve = Curves.easeInOutCubic,
    double alignment = 0.0,
  }) {
    final target = _offsetForIndex(index, alignment);
    if (target != null) animateTo(target, duration: duration, curve: curve);
  }

  /// Jumps to the row (or column, in a horizontal grid) holding [index].
  void jumpToIndex(int index, {double alignment = 0.0}) {
    final target = _offsetForIndex(index, alignment);
    if (target != null) jumpTo(target);
  }

  double? _offsetForIndex(int index, double alignment) {
    final metrics = _metrics;
    if (!hasClients || metrics == null || metrics.itemCount == 0) return null;
    final row = index.clamp(0, metrics.itemCount - 1) ~/ metrics.crossAxisCount;
    final target =
        metrics.leadingExtent +
        row * metrics.rowStride -
        alignment * position.viewportDimension;
    return target.clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  (int, int)? get _visibleRange {
    final metrics = _metrics;
    if (!hasClients ||
        metrics == null ||
        metrics.itemCount == 0 ||
        metrics.rowStride <= 0) {
      return null;
    }
    // Keeps rounding errors from counting a row that only touches the edge.
    const tolerance = 1e-6;
    final start = position.pixels - metrics.leadingExtent;
    final end = start + position.viewportDimension;
    final firstRow = math.max(
      0,
      ((start - metrics.rowExtent) / metrics.rowStride + tolerance).floor() + 1,
    );
    final lastRow = (end / metrics.rowStride - tolerance).ceil() - 1;
    final first = firstRow * metrics.crossAxisCount;
    final last = math.min(
      metrics.itemCount - 1,
      (lastRow + 1) * metrics.crossAxisCount - 1,
    );
    return first <= last ? (first, last) : null;
  }

  void _updateMetrics(_GridMetrics metrics) {
    _metrics = metrics;
    if (_updateScheduled) return;
    _updateScheduled = true;
    // The grid reports its metrics during layout, when listeners must not
    // rebuild widgets.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      if (_disposed) return;
      final range = _visibleRange;
      _firstVisibleIndexNotifier.value = range?.$1;
      _lastVisibleIndexNotifier.value = range?.$2;
    });
  }

  @override
  void detach(ScrollPosition position) {
    super.detach(position);
    if (!hasClients) _metrics = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _firstVisibleIndexNotifier.dispose();
    _lastVisibleIndexNotifier.dispose();
    super.dispose();
  }
}

class _GridMetrics {
  const _GridMetrics({
    required this.itemCount,
    required this.crossAxisCount,
    required this.leadingExtent,
    required this.rowExtent,
    required this.rowStride,
  });

  final int itemCount;
  final int crossAxisCount;

  /// Padding before the first row.
  final double leadingExtent;

  /// Main axis size of a row, without spacing.
  final double rowExtent;

  /// Main axis distance between the starts of two rows.
  final double rowStride;
}

/// Reports the grid's real layout to [controller] each time it is laid out.
class TrackingGridDelegate extends SliverGridDelegateWithFixedCrossAxisCount {
  const TrackingGridDelegate({
    required this.controller,
    required this.itemCount,
    required super.crossAxisCount,
    super.mainAxisSpacing,
    super.crossAxisSpacing,
    super.childAspectRatio,
  });

  final GnGridAnimatorController controller;
  final int itemCount;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final layout = super.getLayout(constraints);
    controller._updateMetrics(
      _GridMetrics(
        itemCount: itemCount,
        crossAxisCount: crossAxisCount,
        leadingExtent: constraints.precedingScrollExtent,
        rowExtent: layout.getGeometryForChildIndex(0).mainAxisExtent,
        rowStride: layout.getGeometryForChildIndex(crossAxisCount).scrollOffset,
      ),
    );
    return layout;
  }

  @override
  bool shouldRelayout(TrackingGridDelegate oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.itemCount != itemCount ||
      super.shouldRelayout(oldDelegate);
}
