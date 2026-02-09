import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';

class FlappyGame extends FlameGame with TapDetector {
  // bird
  double birdY = 300;
  double velocity = 0;
  final double gravity = 900;
  final double jumpForce = -300;

  final double birdX = 80;
  final double birdSize = 100;

  late ui.Image birdImage;
  late ui.Image bgImage;
  late ui.Image pipeImage;
  late ui.Image pipedImage;

  // pipe
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 200;
  final double pipeWidth = 90;

  int score = 0;
  bool gameOver = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    birdImage = await images.load('eyeball.png');
    bgImage = await images.load('bg.png');
    pipeImage = await images.load('pipe.png');
    pipedImage = await images.load('pipedown.png');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameOver) return;

    // physics
    velocity += gravity * dt;
    birdY += velocity * dt;

    // move pipe
    pipeX -= 200 * dt;
    if (pipeX < -pipeWidth) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 250 + 80;
      score++;
    }

    // screen bounds
    if (birdY < 0 || birdY + birdSize > size.y) {
      gameOver = true;
    }

    // collision
    Rect birdRect = Rect.fromLTWH(
      birdX,
      birdY,
      birdSize,
      birdSize,
    );

    Rect topPipeRect = Rect.fromLTWH(
      pipeX,
      0,
      pipeWidth,
      pipeHeight,
    );

    Rect bottomPipeRect = Rect.fromLTWH(
      pipeX,
      pipeHeight + pipeGap,
      pipeWidth,
      size.y,
    );

    if (birdRect.overlaps(topPipeRect) ||
        birdRect.overlaps(bottomPipeRect)) {
      gameOver = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // background
    canvas.drawImageRect(
      bgImage,
      Rect.fromLTWH(
        0,
        0,
        bgImage.width.toDouble(),
        bgImage.height.toDouble(),
      ),
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint(),
    );

      // top pipe (normal, no flip)
canvas.drawImageRect(
  pipeImage,
  Rect.fromLTWH(
    0,
    0,
    pipeImage.width.toDouble(),
    pipeImage.height.toDouble(),
  ),
  Rect.fromLTWH(
    pipeX,
    0,
    pipeWidth,
    pipeHeight,
  ),
  Paint(),
);


    // bottom pipe
    canvas.drawImageRect(
      pipedImage,
      Rect.fromLTWH(
        0,
        0,
        pipedImage.width.toDouble(),
        pipedImage.height.toDouble(),
      ),
      Rect.fromLTWH(
        pipeX,
        pipeHeight + pipeGap,
        pipeWidth,
        size.y,
      ),
      Paint(),
    );

    // bird
    canvas.drawImageRect(
      birdImage,
      Rect.fromLTWH(
        0,
        0,
        birdImage.width.toDouble(),
        birdImage.height.toDouble(),
      ),
      Rect.fromLTWH(
        birdX,
        birdY,
        birdSize,
        birdSize,
      ),
      Paint(),
    );

    // score
    _drawText(canvas, 'Score: $score', 20, 20);

    if (gameOver) {
      _drawText(canvas, 'Game Over', size.x / 2 - 80, size.y / 2);
      _drawText(canvas, 'Tap to Restart', size.x / 2 - 110, size.y / 2 + 40);
    }
  }

  @override
  void onTapDown(TapDownInfo info) {
    if (gameOver) {
      resetGame();
    } else {
      velocity = jumpForce;
    }
  }

  void resetGame() {
    birdY = size.y / 2;
    velocity = 0;
    pipeX = size.x;
    score = 0;
    gameOver = false;
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}
