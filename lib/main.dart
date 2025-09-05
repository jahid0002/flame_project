import 'package:flame/effects.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math; 




void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Scaffold(
        body: GameWidget(game: PhysicsMotionGame()),
      ),
    );
  } 
  // void _updateInputBuffer(String input) {
  //   print('Input received: $input, Current buffer: $inputBuffer');
    
  //   if (input == 'backspace') {
  //     if (inputBuffer.isNotEmpty) {
  //       inputBuffer = inputBuffer.substring(0, inputBuffer.length - 1);
  //     }
  //   } else if (input == 'enter') {
  //     _finishEditing();
  //     return;
  //   } else if (RegExp(r'[0-9.]').hasMatch(input)) {
  //     if (input == '.' && inputBuffer.contains('.'))}}
}

class PhysicsMotionGame extends FlameGame with HasCollisionDetection, HasTappables {
  // Game state
  double acceleration = 20;
  double totalTime = 45;
  double elapsed = 0;
  bool isSimulating = false;
  bool isInputMode = true;
  
  // UI Components
  late RectangleComponent uiPanel;
  late TextComponent titleText;
  late TextComponent formulaText;
  late TextComponent infoText;
  late TextComponent accelerationLabel;
  late TextComponent timeLabel;
  late RectangleComponent accelerationInput;
  late RectangleComponent timeInput;
  late TextComponent accelerationValue;
  late TextComponent timeValue;
  late RectangleComponent startButton;
  late RectangleComponent resetButton;
  late TextComponent startButtonText;
  late TextComponent resetButtonText;
  
  // Game area components
  late RectangleComponent gameArea;
  late RectangleComponent ground;
  late CircleComponent ball;
  List<RectangleComponent> gridLines = [];
  List<CircleComponent> trailDots = [];
  
  // Input handling
  String inputBuffer = '';
  bool isEditingAcceleration = false;
  bool isEditingTime = false;
  
  @override
  Color backgroundColor() => const Color(0xFFF8F9FA);
  
  @override
  Future<void> onLoad() async {
    await _createUI();
    await _createGameArea();
    _updateDisplay();
  }
  
  Future<void> _createUI() async {
    // Main UI Panel
    uiPanel = RectangleComponent(
      position: Vector2.zero(),
      size: Vector2(size.x, 250),
      paint: Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF2C3E50), Color(0xFF34495E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.x, 250)),
    );
    add(uiPanel);
    
    // Title
    titleText = TextComponent(
      text: 'পদার্থবিজ্ঞান গতি সিমুলেটর',
      position: Vector2(size.x / 2, 30),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
    add(titleText);
    
    // Formula
    formulaText = TextComponent(
      text: 'গতির সমীকরণ: s = ut + ½at² (u = 0)',
      position: Vector2(size.x / 2, 60),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white70,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
    add(formulaText);
    
    // Input Fields
    await _createInputFields();
    
    // Buttons
    await _createButtons();
    
    // Info Display
    infoText = TextComponent(
      text: 't = 0.0s, s = 0.0m, v = 0.0m/s',
      position: Vector2(size.x / 2, 220),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 18,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    add(infoText);
  }
  
  Future<void> _createInputFields() async {
    double inputWidth = 150;
    double inputHeight = 40;
    double startX = size.x / 4;
    
    // Acceleration Input
    accelerationLabel = TextComponent(
      text: 'ত্বরণ (m/s²)',
      position: Vector2(startX, 100),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 14,
          color: Colors.white70,
        ),
      ),
    );
    add(accelerationLabel);
    
    accelerationInput = RectangleComponent(
      position: Vector2(startX - inputWidth/2, 110),
      size: Vector2(inputWidth, inputHeight),
      paint: Paint()..color = Colors.white.withOpacity(0.1),
    )..add(RectangleComponent(
      size: Vector2(inputWidth, inputHeight),
      paint: Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withOpacity(0.3),
    ));
    add(accelerationInput);
    
    accelerationValue = TextComponent(
      text: acceleration.toString(),
      position: Vector2(startX, 130),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(accelerationValue);
    
    // Time Input
    double timeX = size.x * 3 / 4;
    
    timeLabel = TextComponent(
      text: 'সময় (s)',
      position: Vector2(timeX, 100),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 14,
          color: Colors.white70,
        ),
      ),
    );
    add(timeLabel);
    
    timeInput = RectangleComponent(
      position: Vector2(timeX - inputWidth/2, 110),
      size: Vector2(inputWidth, inputHeight),
      paint: Paint()..color = Colors.white.withOpacity(0.1),
    )..add(RectangleComponent(
      size: Vector2(inputWidth, inputHeight),
      paint: Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withOpacity(0.3),
    ));
    add(timeInput);
    
    timeValue = TextComponent(
      text: totalTime.toString(),
      position: Vector2(timeX, 130),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(timeValue);
    
    // Make inputs tappable
    accelerationInput.add(TapCallbackComponent(
      onTap: () => _startEditingAcceleration(),
    ));
    
    timeInput.add(TapCallbackComponent(
      onTap: () => _startEditingTime(),
    ));
  }
  
  Future<void> _createButtons() async {
    double buttonWidth = 120;
    double buttonHeight = 40;
    double startX = size.x / 3;
    double resetX = size.x * 2 / 3;
    
    // Start Button
    startButton = RectangleComponent(
      position: Vector2(startX - buttonWidth/2, 165),
      size: Vector2(buttonWidth, buttonHeight),
      paint: Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
        ).createShader(Rect.fromLTWH(0, 0, buttonWidth, buttonHeight)),
    );
    startButton.add(RectangleComponent(
      size: Vector2(buttonWidth, buttonHeight),
      paint: Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withOpacity(0.3),
    ));
    add(startButton);
    
    startButtonText = TextComponent(
      text: 'শুরু করুন',
      position: Vector2(startX, 185),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(startButtonText);
    
    // Reset Button
    resetButton = RectangleComponent(
      position: Vector2(resetX - buttonWidth/2, 165),
      size: Vector2(buttonWidth, buttonHeight),
      paint: Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE67E22), Color(0xFFF39C12)],
        ).createShader(Rect.fromLTWH(0, 0, buttonWidth, buttonHeight)),
    );
    resetButton.add(RectangleComponent(
      size: Vector2(buttonWidth, buttonHeight),
      paint: Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withOpacity(0.3),
    ));
    add(resetButton);
    
    resetButtonText = TextComponent(
      text: 'রিসেট',
      position: Vector2(resetX, 185),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(resetButtonText);
    
    // Make buttons tappable
    startButton.add(TapCallbackComponent(onTap: _startSimulation));
    resetButton.add(TapCallbackComponent(onTap: _resetSimulation));
  }
  
  Future<void> _createGameArea() async {
    // Game Area Background
    gameArea = RectangleComponent(
      position: Vector2(20, 270),
      size: Vector2(size.x - 40, size.y - 290),
      paint: Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.x - 40, size.y - 290)),
    );
    gameArea.add(RectangleComponent(
      size: Vector2(size.x - 40, size.y - 290),
      paint: Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withOpacity(0.3),
    ));
    add(gameArea);
    
    // Ground
    ground = RectangleComponent(
      position: Vector2(30, size.y - 80),
      size: Vector2(size.x - 60, 50),
      paint: Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
        ).createShader(Rect.fromLTWH(0, 0, size.x - 60, 50)),
    );
    add(ground);
    
    // Grid lines
    _createGridLines();
    
    // Ball
    ball = CircleComponent(
      radius: 15,
      position: Vector2(50, size.y - 95),
      anchor: Anchor.center,
      paint: Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFE74C3C), Color(0xFFC0392B)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 15)),
    );
    
    // Glow effect
    ball.add(CircleComponent(
      radius: 25,
      paint: Paint()
        ..color = const Color(0xFFE74C3C).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    ));
    
    add(ball);
  }
  
  void _createGridLines() {
    // Clear existing grid lines
    for (final line in gridLines) {
      line.removeFromParent();
    }
    gridLines.clear();
    
    // Create new grid lines
    double gridWidth = size.x - 80;
    int lineCount = 15;
    
    for (int i = 0; i <= lineCount; i++) {
      double x = 40 + (i * gridWidth / lineCount);
      final line = RectangleComponent(
        position: Vector2(x, size.y - 130),
        size: Vector2(1, 40),
        paint: Paint()..color = Colors.white.withOpacity(0.3),
      );
      gridLines.add(line);
      add(line);
      
      // Add distance markers
      if (i % 3 == 0) {
        final marker = TextComponent(
          text: '${(i * 10).toInt()}m',
          position: Vector2(x, size.y - 135),
          anchor: Anchor.bottomCenter,
          textRenderer: TextPaint(
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white70,
            ),
          ),
        );
        add(marker);
      }
    }
  }
  
  // Input handling methods
  void _startEditingAcceleration() {
    if (isSimulating) return;
    isEditingAcceleration = true;
    isEditingTime = false;
    inputBuffer = '';
    _updateInputDisplay();
  }
  
  void _startEditingTime() {
    if (isSimulating) return;
    isEditingTime = true;
    isEditingAcceleration = false;
    inputBuffer = '';
    _updateInputDisplay();
  }
  
  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is KeyDownEvent) {
      if (isEditingAcceleration || isEditingTime) {
        if (event.logicalKey == LogicalKeyboardKey.backspace) {
          if (inputBuffer.isNotEmpty) {
            inputBuffer = inputBuffer.substring(0, inputBuffer.length - 1);
            _updateInputDisplay();
          }
          return true;
        }
        
        if (event.logicalKey == LogicalKeyboardKey.enter) {
          _finishEditing();
          return true;
        }
        
        // Handle number input
        String? char = event.character;
        if (char != null && (RegExp(r'[0-9.]').hasMatch(char))) {
          if (char == '.' && inputBuffer.contains('.')) return true;
          inputBuffer += char;
          _updateInputDisplay();
          return true;
        }
      }
    }
    return false;
  }
  
  void _updateInputDisplay() {
    if (isEditingAcceleration) {
      accelerationValue.text = inputBuffer.isEmpty ? '0' : inputBuffer;
      accelerationInput.paint = Paint()..color = Colors.blue.withOpacity(0.3);
    } else {
      accelerationInput.paint = Paint()..color = Colors.white.withOpacity(0.1);
    }
    
    if (isEditingTime) {
      timeValue.text = inputBuffer.isEmpty ? '0' : inputBuffer;
      timeInput.paint = Paint()..color = Colors.blue.withOpacity(0.3);
    } else {
      timeInput.paint = Paint()..color = Colors.white.withOpacity(0.1);
    }
  }
  
  void _finishEditing() {
    double value = double.tryParse(inputBuffer) ?? 0;
    
    if (isEditingAcceleration) {
      acceleration = value > 0 ? value : 20;
      accelerationValue.text = acceleration.toString();
      isEditingAcceleration = false;
    }
    
    if (isEditingTime) {
      totalTime = value > 0 ? value : 45;
      timeValue.text = totalTime.toString();
      isEditingTime = false;
    }
    
    _updateInputDisplay();
    _updateDisplay();
  }
  
  void _startSimulation() {
    if (isSimulating) return;
    
    _finishEditing();
    
    if (acceleration <= 0 || totalTime <= 0) return;
    
    isSimulating = true;
    elapsed = 0;
    isInputMode = false;
    
    // Reset ball position
    ball.position = Vector2(50, size.y - 95);
    
    // Clear trail
    _clearTrail();
    
    // Add start effect
    ball.add(ScaleEffect.by(
      Vector2.all(1.5),
      EffectController(
        duration: 0.3,
        alternate: true,
        curve: Curves.elasticOut,
      ),
    ));
    
    _updateDisplay();
  }
  
  void _resetSimulation() {
    isSimulating = false;
    elapsed = 0;
    isInputMode = true;
    
    // Reset ball position
    ball.position = Vector2(50, size.y - 95);
    
    // Clear trail
    _clearTrail();
    
    _updateDisplay();
  }
  
  void _clearTrail() {
    for (final dot in trailDots) {
      dot.removeFromParent();
    }
    trailDots.clear();
  }
  
  void _addTrailDot(Vector2 position) {
    if (trailDots.length > 30) {
      trailDots.first.removeFromParent();
      trailDots.removeAt(0);
    }
    
    final dot = CircleComponent(
      radius: 3,
      paint: Paint()..color = const Color(0xFFE74C3C).withOpacity(0.7),
      position: position.clone(),
      anchor: Anchor.center,
    );
    
    trailDots.add(dot);
    add(dot);
    
    // Fade out effect
    dot.add(OpacityEffect.fadeOut(
      EffectController(duration: 1.5),
      onComplete: () {
        dot.removeFromParent();
        trailDots.remove(dot);
      },
    ));
  }
  
  double displacement(double time) => 0.5 * acceleration * time * time;
  double velocity(double time) => acceleration * time;
  
  void _updateDisplay() {
    double currentTime = isSimulating ? elapsed : 0;
    double s = displacement(currentTime);
    double v = velocity(currentTime);
    
    infoText.text = 't = ${currentTime.toStringAsFixed(1)}s, s = ${s.toStringAsFixed(1)}m, v = ${v.toStringAsFixed(1)}m/s';
    
    // Update button states
    if (isSimulating) {
      startButtonText.text = 'চলছে...';
      startButton.paint = Paint()..color = Colors.grey;
    } else {
      startButtonText.text = 'শুরু করুন';
      startButton.paint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
        ).createShader(Rect.fromLTWH(0, 0, 120, 40));
    }
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (!isSimulating) return;
    
    elapsed += dt;
    
    if (elapsed > totalTime) {
      elapsed = totalTime;
      _completeSimulation();
    }
    
    // Calculate motion
    double s = displacement(elapsed);
    double v = velocity(elapsed);
    
    // Move ball (scale distance to fit screen)
    double maxDistance = displacement(totalTime);
    double progress = s / maxDistance;
    double screenWidth = size.x - 100;
    
    double newX = 50 + (progress * screenWidth);
    ball.position = Vector2(newX, size.y - 95);
    
    // Add trail effect
    if (elapsed % 0.2 < dt) {
      _addTrailDot(ball.position);
    }
    
    _updateDisplay();
  }
  
  bool _completionEffectAdded = false;
  
  void _completeSimulation() {
    if (_completionEffectAdded) return;
    _completionEffectAdded = true;
    
    // Completion particle effect
    for (int i = 0; i < 8; i++) {
      double angle = (i * 2 * math.pi) / 8;
      Vector2 direction = Vector2(math.cos(angle), math.sin(angle));
      
      final particle = CircleComponent(
        radius: 4,
        paint: Paint()..color = const Color(0xFFE74C3C),
        position: ball.position.clone(),
        anchor: Anchor.center,
      );
      
      add(particle);
      
      particle.add(MoveEffect.by(
        direction * 60,
        EffectController(duration: 0.8, curve: Curves.easeOut),
      ));
      
      particle.add(OpacityEffect.fadeOut(
        EffectController(duration: 0.8),
        onComplete: () => particle.removeFromParent(),
      ));
    }
    
    // Reset after a delay
    Future.delayed(const Duration(seconds: 2), () {
      _completionEffectAdded = false;
      _resetSimulation();
    });
  }
}

// Helper component for tap handling
class TapCallbackComponent extends Component with Tappable {
  final VoidCallback onTap;
  
  TapCallbackComponent({required this.onTap});
  
  @override
  bool onTapDown(TapDownInfo info) {
    onTap();
    return true;
  }
}






// import 'package:flame/game.dart';
// import 'package:flame/components.dart';
// import 'package:flutter/material.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: Scaffold(
//         body: GameWidget(
//           game: MotionGame(u: 0, a: 50, t: 50), // টেস্টের জন্য ছোট time দাও
//         ),
//       ),
//     );
//   }
// }

// class MotionGame extends FlameGame {
//   final double u; // initial velocity
//   final double a; // acceleration
//   final double t; // total time input (seconds)
//   final double maxUiTime = 60; 

//   MotionGame({
//     required this.u,
//     required this.a,
//     required this.t,
//   });

//   RectangleComponent? background;
//   CircleComponent? ball;
//   TextComponent? infoText;

//   double elapsed = 0;
//   late double scale;

//   final double ballMoveFraction = 0.2;

//   @override
//   Future<void> onLoad() async {
//     // Scale factor হিসাব
//     scale = (t <= maxUiTime) ? 1.0 : (t / maxUiTime);

//     // Info text
//     infoText = TextComponent(
//       text: "t=0s, s=0m",
//       position: Vector2(20, 20),
//       anchor: Anchor.topLeft,
//       textRenderer: TextPaint(
//         style: const TextStyle(
//           fontSize: 18,
//           color: Colors.black,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//     add(infoText!);
//   }

//   @override
//   void onGameResize(Vector2 canvasSize) {
//     super.onGameResize(canvasSize);

//     background?.removeFromParent();

//     // Custom Background with stripes
//     background = RectangleComponent(
//       position: Vector2(0, 0),
//       size: Vector2(canvasSize.x * 100, canvasSize.y),
//       paint: Paint()..color = Colors.lightBlueAccent,
//     );

//     // vertical stripes
//     for (double x = 0; x < canvasSize.x * 100; x += 100) {
//       final stripe = RectangleComponent(
//         position: Vector2(x, 0),
//         size: Vector2(5, canvasSize.y), // vertical line
//         paint: Paint()..color = Colors.blueGrey,
//       );
//       background!.add(stripe);
//     }

//     add(background!);

//     // Ball set
//     ball?.removeFromParent();
//     ball = CircleComponent(
//       radius: 25,
//       paint: Paint()..color = Colors.deepOrange,
//       position: Vector2(0, canvasSize.y - 100),
//       anchor: Anchor.center,
//     );
//     add(ball!);
//   }

//   double displacement(double time) {
//     return u * time + 0.5 * a * time * time;
//   }

//   @override
//   void update(double dt) {
//     super.update(dt);

//     if (ball == null || background == null || infoText == null) return;

//     elapsed += dt;
//     double currentT = elapsed / scale;

//     if (currentT > t) return; // motion শেষ

//     double s = displacement(currentT);

//     double phase1EndTime = t * ballMoveFraction;
//     double screenMidX = size.x / 2;

//     if (currentT <= phase1EndTime) {
//       double maxS = displacement(phase1EndTime);
//       double normalized = (s / maxS).clamp(0, 1);
//       ball!.x = normalized * screenMidX;
//     } else {
//       ball!.x = screenMidX;

//       double extraS = displacement(currentT) - displacement(phase1EndTime);

//       // background move একই সূত্রে, কিন্তু ধীর গতি visual feel এর জন্য
//       background!.x = -extraS * 0.05;
//     }

//     // Info update
//     infoText!.text = "t=${currentT.toStringAsFixed(1)}s, s=${s.toStringAsFixed(1)}m";
//   }
// }
