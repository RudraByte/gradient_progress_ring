# gradient_progress_ring

A circular progress indicator painted with a sweep gradient.

- Smooth implicit animation whenever `value` changes, and no jump if it changes again mid-animation
- Indeterminate spinner mode: pass `value: null`
- Rounded caps that keep the gradient's first color (no color bleeding at the start)
- Live center label through `builder`, which counts up along with the ring
- Theme-aware defaults (primary → tertiary), accessibility semantics built in
- No dependencies beyond Flutter

## Install

```sh
flutter pub add gradient_progress_ring
```

## Usage

```dart
import 'package:gradient_progress_ring/gradient_progress_ring.dart';

GradientProgressRing(
  value: 0.72,                 // 0.0–1.0, or null for a spinner
  size: 120,
  strokeWidth: 12,
  colors: const [Colors.purple, Colors.pink, Colors.orange],
  builder: (context, value) => Text('${(value! * 100).round()}%'),
)
```

Change `value` (for example with `setState`) and the ring animates to it.

### Indeterminate

```dart
const GradientProgressRing(value: null)
```

### Static center content

```dart
GradientProgressRing(
  value: progress,
  child: const Icon(Icons.cloud_download),
)
```

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `value` | required | Progress 0.0–1.0 (clamped), or `null` for indeterminate |
| `size` | `64` | Width and height |
| `strokeWidth` | `8` | Ring thickness |
| `colors` | theme primary → tertiary | Gradient colors (2 or more) |
| `stops` | evenly spaced | Gradient stops, one per color |
| `trackColor` | faint primary | Unfilled track; use a transparent color to hide it |
| `strokeCap` | `StrokeCap.round` | Arc end shape |
| `startAngle` | `-pi / 2` (12 o'clock) | Where progress begins; fills clockwise |
| `duration` | `600ms` | Animation length between values |
| `curve` | `Curves.easeOutCubic` | Animation curve |
| `indeterminateSweep` | `0.3` | Arc length while spinning |
| `indeterminatePeriod` | `1200ms` | Time per revolution while spinning |
| `child` | – | Widget in the middle |
| `builder` | – | `(context, animatedValue)` builder for the middle |
| `semanticsLabel` / `semanticsValue` | – / `"NN%"` | Accessibility |

The painter is public as `GradientRingPainter` if you want to draw the ring inside your own `CustomPaint`.

## Example

A runnable demo is in [`example/`](example/lib/main.dart). To run it:

```sh
cd example
flutter create .   # generates platform folders the first time
flutter run
```

## License

MIT
