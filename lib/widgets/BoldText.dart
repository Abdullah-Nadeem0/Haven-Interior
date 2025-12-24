import 'package:flutter/material.dart';

class BoldText extends StatelessWidget {
  final double size;
  final String font;
  final String text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow textoverflow;

  const BoldText({
    super.key,
    this.size = 20,
    this.font = "font30",
    this.color,
    this.align,
    this.textoverflow = TextOverflow.ellipsis,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      overflow: textoverflow,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.bold,
        fontFamily: font,
        color: color ?? Colors.black, // fallback if color is null
      ),
    );
  }
}
