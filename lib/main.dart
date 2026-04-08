import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Overlap Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Overlap Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<Offset> animationA;
  late Animation<Offset> animationB;

  static const double baseWidth = 300;
  static const double baseHeight = 300;

  double clamp(double value, double min, double max) {
    return value.clamp(min, max);
  }

  Rect baseRect = const Rect.fromLTWH(50, 100, baseWidth, baseHeight);

  Rect widgetARect = Rect.zero;
  Rect widgetBRect = Rect.zero;

  double coverage = 0;

  static const double widthA = 100;
  static const double heightA = 100;

  static const double widthB = 100;
  static const double heightB = 100;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    animationA = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(200, 200),
    ).animate(controller);

    animationB = Tween<Offset>(
      begin: const Offset(200, 0),
      end: const Offset(0, 200),
    ).animate(controller);

    controller.addListener(() {
      setState(() {
        widgetARect = Rect.fromLTWH(
          clamp(
            animationA.value.dx + 50,
            baseRect.left,
            baseRect.right - widthA,
          ),
          clamp(
            animationA.value.dy + 100,
            baseRect.top,
            baseRect.bottom - heightA,
          ),
          widthA,
          heightA,
        );

        widgetBRect = Rect.fromLTWH(
          clamp(
            animationB.value.dx + 50,
            baseRect.left,
            baseRect.right - widthB,
          ),
          clamp(
            animationB.value.dy + 100,
            baseRect.top,
            baseRect.bottom - heightB,
          ),
          widthB,
          heightB,
        );

        coverage = calculateCoverage();
      });
    });

    controller.repeat(reverse: false);
  }

  double calculateCoverage() {
    final overlapAB = widgetBRect.intersect(widgetARect);

    final areaA = widgetARect.width * widgetARect.height;
    final areaB = widgetBRect.width * widgetBRect.height;
    final totalAreaAB = areaA + areaB - (overlapAB.isEmpty ? 0 : overlapAB.width * overlapAB.height);

    double areaABCovered = overlapAB.isEmpty
        ? 0
        : overlapAB.width * overlapAB.height;

    return (areaABCovered / totalAreaAB) * 100;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.title} (${coverage.toStringAsFixed(1)}%)"),
      ),
      body: Stack(
        children: [
          // Base
          Positioned(
            left: baseRect.left,
            top: baseRect.top,
            child: Container(
              width: baseRect.width,
              height: baseRect.height,
              color: Colors.blue.withValues(alpha: 0.3),
            ),
          ),

          // Widget A
          Positioned(
            left: widgetARect.left,
            top: widgetARect.top,
            child: Container(
              width: widthA,
              height: heightA,
              color: Colors.red.withValues(alpha: 0.6),
            ),
          ),

          // Widget B
          Positioned(
            left: widgetBRect.left,
            top: widgetBRect.top,
            child: Container(
              width: widthB,
              height: heightB,
              color: Colors.green.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (controller.isAnimating) {
            controller.stop();
          } else {
            controller.repeat(reverse: false);
          }
        },
        child: Icon(controller.isAnimating ? Icons.pause : Icons.play_arrow),
      ),
    );
  }
}
