import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget(
          game: MotionGame(u: 0, a: 50, t: 50), // টেস্টের জন্য ছোট time দাও
        ),
      ),
    );
  }
}

class MotionGame extends FlameGame {
  final double u; // initial velocity
  final double a; // acceleration
  final double t; // total time input (seconds)
  final double maxUiTime = 60; // UI max time (seconds)

  MotionGame({
    required this.u,
    required this.a,
    required this.t,
  });

  RectangleComponent? background;
  CircleComponent? ball;
  TextComponent? infoText;

  double elapsed = 0;
  late double scale;

  final double ballMoveFraction = 0.2;

  @override
  Future<void> onLoad() async {
    // Scale factor হিসাব
    scale = (t <= maxUiTime) ? 1.0 : (t / maxUiTime);

    // Info text
    infoText = TextComponent(
      text: "t=0s, s=0m",
      position: Vector2(20, 20),
      anchor: Anchor.topLeft,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 18,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(infoText!);
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);

    background?.removeFromParent();

    // Custom Background with stripes
    background = RectangleComponent(
      position: Vector2(0, 0),
      size: Vector2(canvasSize.x * 100, canvasSize.y),
      paint: Paint()..color = Colors.lightBlueAccent,
    );

    // vertical stripes
    for (double x = 0; x < canvasSize.x * 100; x += 100) {
      final stripe = RectangleComponent(
        position: Vector2(x, 0),
        size: Vector2(5, canvasSize.y), // vertical line
        paint: Paint()..color = Colors.blueGrey,
      );
      background!.add(stripe);
    }

    add(background!);

    // Ball set
    ball?.removeFromParent();
    ball = CircleComponent(
      radius: 25,
      paint: Paint()..color = Colors.deepOrange,
      position: Vector2(0, canvasSize.y - 100),
      anchor: Anchor.center,
    );
    add(ball!);
  }

  double displacement(double time) {
    return u * time + 0.5 * a * time * time;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (ball == null || background == null || infoText == null) return;

    elapsed += dt;
    double currentT = elapsed / scale;

    if (currentT > t) return; // motion শেষ

    double s = displacement(currentT);

    double phase1EndTime = t * ballMoveFraction;
    double screenMidX = size.x / 2;

    if (currentT <= phase1EndTime) {
      double maxS = displacement(phase1EndTime);
      double normalized = (s / maxS).clamp(0, 1);
      ball!.x = normalized * screenMidX;
    } else {
      ball!.x = screenMidX;

      double extraS = displacement(currentT) - displacement(phase1EndTime);

      // background move একই সূত্রে, কিন্তু ধীর গতি visual feel এর জন্য
      background!.x = -extraS * 0.05;
    }

    // Info update
    infoText!.text = "t=${currentT.toStringAsFixed(1)}s, s=${s.toStringAsFixed(1)}m";
  }
}
