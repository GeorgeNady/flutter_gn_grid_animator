## 1.1.0

* **Feature**: Added `controller` to `GnGridAnimator`. It accepts any `ScrollController`.
* **Feature**: Added `GnGridAnimatorController`, a `ScrollController` with `scrollToIndex` and `jumpToIndex`.
* **Feature**: Added `firstVisibleIndex` and `lastVisibleIndex` to `GnGridAnimatorController`, with `firstVisibleIndexListenable` and `lastVisibleIndexListenable` for real-time UI updates.
* **Feature**: Added `onScrollReverse` and `onScrollForward` callbacks for scroll direction detection.
* **Enhancement**: Added `scrollDirection` and `clipBehavior` parameters.

## 1.0.0

* Initial release of `gn_grid_animator`.
* Staggered slide and fade animations for grid items.
