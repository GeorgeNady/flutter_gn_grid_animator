# gn_grid_animator

A customizable Flutter widget for creating animated grids with smooth index-based scrolling, scroll direction detection, and staggered animations.

## Features

- **Staggered Animations**: Grid items slide and fade in automatically.
- **Unified Controller**: `GnGridAnimatorController` extends `ScrollController`, giving you standard offset control plus index-based scrolling (`scrollToIndex`, `jumpToIndex`).
- **Position Tracking**: Read the visible indices (`firstVisibleIndex`, `lastVisibleIndex`) at any time.
- **Real-Time Observation**: Observe the visible indices through `ValueListenable`, without rebuilding the whole grid.
- **Scroll Callbacks**: Detect scroll direction with `onScrollReverse` and `onScrollForward`.
- **Flexible Layout**: Vertical and horizontal scrolling, spacing, aspect ratio, and custom physics.

## Getting started

Add the package to your `pubspec.yaml` from GitHub:

```yaml
dependencies:
  gn_grid_animator:
    git:
      url: https://github.com/GeorgeNady/flutter_gn_grid_animator.git
      ref: main
```

## Usage

### Simple example with scroll callbacks

```dart
GnGridAnimator(
  crossAxisCount: 3,
  onScrollReverse: () => print('Scrolling towards the end'),
  onScrollForward: () => print('Scrolling towards the start'),
  children: List.generate(
    30,
    (index) => Card(child: Center(child: Text('Item $index'))),
  ),
)
```

### Using the controller

```dart
final _controller = GnGridAnimatorController();

@override
void dispose() {
  _controller.dispose();
  super.dispose();
}

// Scroll to the row that holds item 10
void _goToItemTen() => _controller.scrollToIndex(10);

@override
Widget build(BuildContext context) {
  return Column(
    children: [
      ValueListenableBuilder<int?>(
        valueListenable: _controller.firstVisibleIndexListenable,
        builder: (context, firstIndex, _) => Text('Top item: $firstIndex'),
      ),
      Expanded(
        child: GnGridAnimator(
          controller: _controller,
          children: myWidgets,
        ),
      ),
    ],
  );
}
```

The grid must scroll by itself for index-based scrolling to work. If it sits inside another scroll view with unbounded height, it shows all its items and has nothing to scroll.

Attach a `GnGridAnimatorController` to one grid at a time.

## Parameters

### GnGridAnimator

| Parameter | Type | Default | Description |
|---|---|---|---|
| `children` | `List<Widget>` | **Required** | The widgets to animate. |
| `crossAxisCount` | `int` | `2` | Number of columns (rows in a horizontal grid). |
| `mainAxisSpacing` | `double` | `8` | Spacing along the scroll direction. |
| `crossAxisSpacing` | `double` | `8` | Spacing across the scroll direction. |
| `childAspectRatio` | `double` | `1` | Ratio of an item's cross-axis size to its main-axis size. |
| `controller` | `ScrollController?` | `null` | A `GnGridAnimatorController` for index-based features, or a standard `ScrollController`. |
| `onScrollReverse` | `VoidCallback?` | `null` | Called when the user scrolls towards the end. |
| `onScrollForward` | `VoidCallback?` | `null` | Called when the user scrolls towards the start. |
| `durationInMillis` | `int?` | `300` | Duration of each item's animation. |
| `verticalOffset` | `double?` | `50.0` | Initial vertical offset for the slide animation. |
| `horizontalOffset` | `double?` | `0.0` | Initial horizontal offset for the slide animation. |
| `padding` | `EdgeInsetsGeometry?` | `null` | Padding around the grid. |
| `scrollDirection` | `Axis` | `Axis.vertical` | The direction in which the grid scrolls. |
| `curve` | `Curve?` | `Curves.easeInOut` | The curve of the slide animation. |
| `physics` | `ScrollPhysics?` | `ScrollPhysics()` | How the grid responds to user input. |
| `shrinkWrap` | `bool` | `true` | Whether the grid wraps its content. |
| `clipBehavior` | `Clip` | `Clip.hardEdge` | How to clip the grid's content. |

## License

Apache License 2.0
