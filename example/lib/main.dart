import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gradient_progress_ring/gradient_progress_ring.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gradient_progress_ring demo',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  double _value = 0.35;
  final _random = math.Random();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GradientProgressRing')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 32,
          children: [
            // Big ring with a label that counts along with the animation.
            GradientProgressRing(
              value: _value,
              size: 180,
              strokeWidth: 16,
              colors: const [
                Color(0xFF7F00FF),
                Color(0xFFE100FF),
                Color(0xFFFF6A00),
              ],
              semanticsLabel: 'Demo progress',
              builder: (context, value) => Text(
                '${(value! * 100).round()}%',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 24,
              children: [
                // Theme colors, butt caps, icon in the middle.
                GradientProgressRing(
                  value: _value,
                  size: 72,
                  strokeCap: StrokeCap.butt,
                  child: const Icon(Icons.cloud_download),
                ),
                // Indeterminate spinner.
                const GradientProgressRing(
                  value: null,
                  size: 72,
                  colors: [Color(0x0000C6FF), Color(0xFF0072FF)],
                  trackColor: Color(0x00000000),
                ),
              ],
            ),
            Slider(
              value: _value,
              onChanged: (v) => setState(() => _value = v),
            ),
            FilledButton(
              onPressed: () => setState(() => _value = _random.nextDouble()),
              child: const Text('Random value'),
            ),
          ],
        ),
      ),
    );
  }
}
