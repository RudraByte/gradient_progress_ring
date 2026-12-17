import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_progress_ring/gradient_progress_ring.dart';

Widget _wrap(Widget child) => MaterialApp(home: Center(child: child));

GradientRingPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(GradientProgressRing),
      matching: find.byType(CustomPaint),
    ),
  );
  return paint.painter! as GradientRingPainter;
}

void main() {
  testWidgets('renders at the requested size', (tester) async {
    await tester.pumpWidget(_wrap(const GradientProgressRing(
      value: 0.5,
      size: 120,
    )));
    expect(tester.getSize(find.byType(GradientProgressRing)),
        const Size(120, 120));
  });

  testWidgets('starts at the initial value without animating', (tester) async {
    await tester.pumpWidget(_wrap(const GradientProgressRing(value: 0.4)));
    expect(_painter(tester).progress, closeTo(0.4, 1e-9));
  });

  testWidgets('clamps values outside 0..1', (tester) async {
    await tester.pumpWidget(_wrap(const GradientProgressRing(value: 1.7)));
    expect(_painter(tester).progress, 1.0);

    await tester.pumpWidget(_wrap(const GradientProgressRing(value: -3)));
    await tester.pumpAndSettle();
    expect(_painter(tester).progress, 0.0);
  });

  testWidgets('animates smoothly to a new value', (tester) async {
    await tester.pumpWidget(_wrap(const GradientProgressRing(
      value: 0.0,
      duration: Duration(milliseconds: 400),
      curve: Curves.linear,
    )));

    await tester.pumpWidget(_wrap(const GradientProgressRing(
      value: 1.0,
      duration: Duration(milliseconds: 400),
      curve: Curves.linear,
    )));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_painter(tester).progress, closeTo(0.5, 0.01));

    await tester.pumpAndSettle();
    expect(_painter(tester).progress, 1.0);
  });

  testWidgets('retargeting mid-animation continues from the current value',
      (tester) async {
    const d = Duration(milliseconds: 400);
    await tester.pumpWidget(_wrap(const GradientProgressRing(
        value: 0, duration: d, curve: Curves.linear)));
    await tester.pumpWidget(_wrap(const GradientProgressRing(
        value: 1, duration: d, curve: Curves.linear)));
    await tester.pump(const Duration(milliseconds: 200)); // ~0.5

    await tester.pumpWidget(_wrap(const GradientProgressRing(
        value: 0, duration: d, curve: Curves.linear)));
    // No jump: the first frame after retargeting is still ~0.5.
    expect(_painter(tester).progress, closeTo(0.5, 0.01));
    await tester.pumpAndSettle();
    expect(_painter(tester).progress, 0.0);
  });

  testWidgets('builder receives the animated value', (tester) async {
    await tester.pumpWidget(_wrap(GradientProgressRing(
      value: 0.25,
      builder: (context, v) => Text('${(v! * 100).round()}%'),
    )));
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('shows a child in the middle', (tester) async {
    await tester.pumpWidget(_wrap(const GradientProgressRing(
      value: 0.5,
      child: Icon(Icons.download),
    )));
    expect(find.byIcon(Icons.download), findsOneWidget);
  });

  testWidgets('indeterminate mode spins', (tester) async {
    await tester.pumpWidget(_wrap(const GradientProgressRing(value: null)));
    final first = _painter(tester).rotation;
    await tester.pump(const Duration(milliseconds: 300));
    expect(_painter(tester).rotation, isNot(first));
    expect(_painter(tester).progress, 0.3);

    // Switching to determinate stops the spinner so the tree can settle.
    await tester.pumpWidget(_wrap(const GradientProgressRing(value: 0.8)));
    await tester.pumpAndSettle();
    expect(_painter(tester).rotation, 0);
  });

  testWidgets('exposes semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(const GradientProgressRing(
      value: 0.72,
      semanticsLabel: 'Upload',
    )));
    expect(
      tester.getSemantics(find.byType(GradientProgressRing)),
      matchesSemantics(label: 'Upload', value: '72%'),
    );
    handle.dispose();
  });

  test('painter repaints only when something changed', () {
    const colors = [Color(0xFF000000), Color(0xFFFFFFFF)];
    const a = GradientRingPainter(
      progress: 0.5,
      strokeWidth: 8,
      colors: colors,
      trackColor: Color(0x11000000),
    );
    const same = GradientRingPainter(
      progress: 0.5,
      strokeWidth: 8,
      colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
      trackColor: Color(0x11000000),
    );
    const moved = GradientRingPainter(
      progress: 0.6,
      strokeWidth: 8,
      colors: colors,
      trackColor: Color(0x11000000),
    );
    expect(a.shouldRepaint(same), isFalse);
    expect(a.shouldRepaint(moved), isTrue);
  });
}
