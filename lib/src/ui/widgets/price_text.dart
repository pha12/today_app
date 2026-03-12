import 'package:flutter/material.dart';

class PriceText extends StatelessWidget {
  final int amount;
  final bool bold;
  const PriceText({super.key, required this.amount, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.w600,
      color: Colors.black87,
    );
    return Text('${amount.toString()} Fr', style: style);
  }
}

