// Хоолны бодит зургийг харуулах widget.
// Зураг олдохгүй бол хоолны emoji-г харуулна.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FoodImage extends StatelessWidget {
  final String image;
  final String emoji;
  final double? width;
  final double? height;
  final double radius;
  final double emojiSize;

  const FoodImage({
    super.key,
    required this.image,
    required this.emoji,
    this.width,
    this.height,
    this.radius = 12,
    this.emojiSize = 40,
  });

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.primaryLight,
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: emojiSize)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        image,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _placeholder(),
      ),
    );
  }
}
